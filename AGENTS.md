# Project guidance

## Graphify

- Build or refresh the graph with `uv run scripts/graphify-project.py` from this directory.
  Dependencies are pinned in the script; no API key is needed.
- For codebase questions, query `graphify-out/graph.json` first with
  `graphify query "<question>"`. Use `graphify explain "<component>"` and
  `graphify path "<A>" "<B>"` for focused exploration, then verify relevant source.
- After changing source, rebuild with `uv run scripts/graphify-project.py`.
  This project-specific command supersedes the generic `graphify update .`
  instruction: upstream Graphify does not support QML extraction.
- Dependencies point from a consuming component to its dependency. For impact
  analysis use `graphify affected "<component>" --relation depends_on`
  or inspect incoming edges.
- The graph covers QML components and Python/shell scripts. It omits external
  APIs, computed Loader URLs, inherited context properties and asset semantics.
  Check `graphify-out/GRAPH_REPORT.md` for parser warnings and scope.
- Generated output is ignored by Git. Rebuild when missing or stale.
