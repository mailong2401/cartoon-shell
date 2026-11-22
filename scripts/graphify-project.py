# /// script
# requires-python = ">=3.11"
# dependencies = ["graphifyy==0.9.103", "tree-sitter-qmljs==0.3.1"]
# ///
"""Build the project's Graphify graph, including QML which upstream skips.

Run: uv run scripts/graphify-project.py
This is a full, local structural rebuild. No LLM or API key is used.
"""

from collections import Counter, defaultdict
import json
from pathlib import Path
import subprocess
import sys
import warnings

from graphify.analyze import god_nodes, suggest_questions, surprising_connections
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.diagnostics import diagnose_extraction, format_diagnostic_report
from graphify.export import to_html, to_json
from graphify.extract import extract
from graphify.ids import normalize_id
from graphify.report import generate
from tree_sitter import Language, Parser
import tree_sitter_qmljs


ROOT = Path(__file__).resolve().parent.parent


def walk(node):
    yield node
    if node.type not in {"ui_import", "comment"}:
        for child in node.named_children:
            yield from walk(child)


def text(node):
    return node.text.decode("utf-8") if node is not None else ""


def component_id(path):
    return normalize_id(path.with_suffix("").as_posix() + "_component")


def extract_qml(root, paths):
    # The QML grammar currently returns the legacy integer language handle.
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", DeprecationWarning)
        parser = Parser(Language(tree_sitter_qmljs.language()))
    trees = {path: parser.parse((root / path).read_bytes()).root_node for path in paths}
    singletons = {
        path for path in paths
        if any(n.type == "ui_pragma" and "Singleton" in text(n)
               for n in trees[path].named_children)
    }
    nodes, edges, issues = [], [], []
    for path, tree in trees.items():
        empty = not (root / path).read_text().strip()
        nodes.append({
            "id": component_id(path), "label": path.stem, "file_type": "code",
            "source_file": path.as_posix(), "source_location": "L1",
            "language": "qml", "singleton": path in singletons,
            "empty_placeholder": empty, "_origin": "ast",
        })
        if tree.has_error and not empty:
            issues.append(f"{path}: QML parser reported syntax errors; extraction is partial")

    for path, tree in trees.items():
        # QML resolves unqualified types from the current directory and imports.
        directories = defaultdict(set)
        directories[""].add(path.parent)
        for imp in tree.named_children:
            if imp.type != "ui_import":
                continue
            source = text(imp.child_by_field_name("source"))
            alias = text(imp.child_by_field_name("alias"))
            if source.startswith("qs."):
                directory = root.joinpath(*source.split(".")[1:])
            elif source.startswith(('"', "'")):
                directory = (root / path.parent / source[1:-1]).resolve()
            else:
                continue  # Qt and Quickshell APIs are outside this project.
            if directory.is_relative_to(root):
                directories[alias].add(directory.relative_to(root))

        inline = {
            text(n.child_by_field_name("name")) for n in walk(tree)
            if n.type == "ui_inline_component"
        }

        def resolve(name):
            namespace, _, stem = name.rpartition(".")
            if not namespace and stem in inline:
                return None
            candidates = [
                directory / f"{stem}.qml" for directory in directories[namespace]
                if directory / f"{stem}.qml" in trees
            ]
            local = path.parent / f"{stem}.qml"
            if not namespace and local in candidates:
                return local
            return candidates[0] if len(candidates) == 1 else None

        dependencies = defaultdict(list)
        for node in walk(tree):
            target, kind = None, None
            type_name = node.child_by_field_name("type_name")
            if type_name is not None:
                target, kind = resolve(text(type_name)), "instantiates"
            elif node.type in {"member_expression", "identifier"}:
                name = text(node)
                candidate = resolve(name)
                if candidate in singletons:
                    target, kind = candidate, "references_singleton"
            elif node.type == "string":
                # Only literal QML paths are resolved; computed URLs are omitted.
                value = text(node)[1:-1]
                if value.endswith(".qml"):
                    candidate = (root / path.parent / value).resolve()
                    if candidate.is_relative_to(root):
                        relative = candidate.relative_to(root)
                        if relative in trees:
                            target, kind = relative, "references_qml_path"
            if target is not None and target != path:
                evidence = {"kind": kind, "source_location": f"L{node.start_point.row + 1}"}
                if evidence not in dependencies[target]:
                    dependencies[target].append(evidence)
        for target, evidence in sorted(dependencies.items()):
            edges.append({
                "source": component_id(path), "target": component_id(target),
                "relation": "depends_on", "confidence": "EXTRACTED",
                "confidence_score": 1.0, "weight": 1.0, "_origin": "ast",
                "source_file": path.as_posix(),
                "source_location": evidence[0]["source_location"], "evidence": evidence,
            })
    return {"nodes": nodes, "edges": edges}, issues


def build():
    output = ROOT / "graphify-out"
    output.mkdir(exist_ok=True)
    # Respect Git ignore rules and exclude symlinks, outputs, assets and secrets.
    listing = subprocess.check_output(
        ["git", "ls-files", "-co", "--exclude-standard", "-z"], cwd=ROOT
    ).decode().split("\0")
    paths = sorted({
        Path(p) for p in listing if p
        and Path(p).suffix in {".qml", ".py", ".sh", ".js"}
        and not (ROOT / p).is_symlink() and (ROOT / p).is_file()
        and Path(p).parts[0] not in {"graphify-out", "assets"}
    })
    qml_paths = [p for p in paths if p.suffix == ".qml"]
    detection = {
        "scan_root": str(ROOT), "total_files": len(paths),
        "total_words": sum(len((ROOT / p).read_text().split()) for p in paths),
        "files": {"code": [str(ROOT / p) for p in paths]},
    }
    print(f"Corpus: {len(paths)} code files ({len(qml_paths)} QML), "
          f"~{detection['total_words']:,} words", flush=True)
    qml, issues = extract_qml(ROOT, qml_paths)
    native = extract([ROOT / p for p in paths if p.suffix != ".qml"],
                     cache_root=ROOT, root=ROOT, parallel=False)
    extraction = {
        "nodes": qml["nodes"] + native["nodes"],
        "edges": qml["edges"] + native["edges"],
        "input_tokens": 0, "output_tokens": 0,
    }
    # DiGraph stores one edge per pair. Preserve every native relation as evidence.
    grouped = {}
    for edge in extraction["edges"]:
        pair = edge["source"], edge["target"]
        if pair not in grouped:
            grouped[pair] = dict(edge)
            grouped[pair]["evidence"] = list(edge.get("evidence", []))
        evidence = {k: edge[k] for k in ("relation", "source_file", "source_location") if k in edge}
        if evidence not in grouped[pair]["evidence"]:
            grouped[pair]["evidence"].append(evidence)
    extraction["edges"] = list(grouped.values())
    graph = build_from_json(extraction, root=str(ROOT), directed=True)
    if not graph:
        raise RuntimeError("Extraction is empty; existing graph was preserved")
    communities = cluster(graph)
    cohesion = score_all(graph, communities)
    labels = {}
    directory_labels = {
        ".": "Script Runtime Dependencies",
        "components": "Shared UI Components",
        "modules/bar/widget": "Bar Status Widgets",
        "modules/bar/layout/style1": "Bar Layout Components",
        "modules/panels/settings": "Settings Panels",
        "modules/panels/dashboard": "Dashboard Cards",
        "modules/panels/music": "Music Player Controls",
        "modules/panels/weather": "Weather Display",
        "modules/panels/settings/appearance": "Appearance Settings",
        "modules/panels/settings/appearance/dashboard": "Dashboard Appearance",
        "modules/panels/settings/general": "General Settings",
        "scripts": "Development and System Scripts",
    }
    for cid, members in communities.items():
        directories = Counter(
            str(Path(graph.nodes[n].get("source_file", "external")).parent)
            for n in members
        )
        directory = directories.most_common(1)[0][0]
        labels[cid] = directory_labels.get(directory, Path(directory).name + " Components")
        if len(members) == 1:
            labels[cid] = graph.nodes[members[0]].get("label", labels[cid]) + " Settings"
    gods = god_nodes(graph)
    surprises = surprising_connections(graph, communities)
    questions = suggest_questions(graph, communities, labels)
    # Full rebuild deliberately supports deleted/renamed QML components.
    to_json(graph, communities, str(output / "graph.json"), force=True,
            community_labels=labels)
    # Build resolves native external-import stubs before checking final integrity.
    health = diagnose_extraction(json.loads((output / "graph.json").read_text()),
                                 directed=True, root=str(ROOT))
    print(format_diagnostic_report(health))
    report = generate(graph, communities, cohesion, labels, gods, surprises,
                      detection, {"input": 0, "output": 0}, str(ROOT),
                      suggested_questions=questions)
    scope = (
        "\n## Project extraction scope\n\n"
        "QML dependencies come from tree-sitter-qmljs: local component types, "
        "imported singleton references and literal QML file paths. Each edge "
        "stores its source lines and evidence. Python and shell use Graphify's "
        "native extractors. External Qt/Quickshell APIs, computed Loader URLs, "
        "inherited context properties, assets and document semantics are not indexed. "
        "This is a component dependency graph, not a complete runtime call graph.\n\n"
        "Rebuild with `uv run scripts/graphify-project.py`; plain `graphify update .` "
        "does not extract QML. All extraction is local; LLM tokens: 0.\n\n"
        "`graphify-out/` is generated and ignored by Git.\n"
    )
    empty = [n["source_file"] for n in qml["nodes"] if n["empty_placeholder"]]
    if empty:
        scope += "\nEmpty QML placeholders (file nodes only):\n\n"
        scope += "\n".join(f"- {path}" for path in empty) + "\n"
    self_loops = [
        f"{graph.nodes[s].get('label', s)} ({data.get('source_file')}:{data.get('source_location')})"
        for s, t, data in graph.edges(data=True) if s == t
    ]
    if self_loops:
        scope += "\nDiagnostic self-loops (recursive calls): " + ", ".join(self_loops) + ".\n"
    if issues:
        scope += "\nParser warnings:\n\n" + "\n".join(f"- {i}" for i in issues) + "\n"
    (output / "GRAPH_REPORT.md").write_text(report + scope)
    (output / ".graphify_labels.json").write_text(json.dumps(labels, indent=2))
    (output / ".graphify_python").write_text(sys.executable)
    (output / ".graphify_root").write_text(str(ROOT))
    (output / "health.json").write_text(json.dumps(health, indent=2))
    if not to_html(graph, communities, str(output / "graph.html"), community_labels=labels):
        raise RuntimeError("Graphify could not export the HTML graph")
    print(f"Graph: {len(graph)} nodes, {graph.number_of_edges()} edges, "
          f"{len(communities)} communities; LLM tokens: 0")
    for issue in issues:
        print(f"WARNING: {issue}")
    if empty:
        print(f"Empty QML placeholders: {len(empty)} (listed in GRAPH_REPORT.md)")
    print(f"Outputs: {output}")


if __name__ == "__main__":
    build()
