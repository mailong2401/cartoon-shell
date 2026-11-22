import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import qs.components

ShellRoot {
    Window {
        id: window
        visible: true
        width: 512
        height: 896
        color: "#10141f"
        Rectangle { anchors.fill: parent; color: "#10141f" }
        Grid {
            id: samples
            width: 512
            height: 384
            columns: 8
            Repeater {
                model: 48
                Item {
                    required property int index
                    width: 64
                    height: 64
                    PacmanSprite {
                        anchors.centerIn: parent
                        width: parent.index % 2 === 0 ? 22 : 32
                        height: width
                        pixelStyle: Math.floor(parent.index / 2) % 2 === 0
                        facing: [0, 90, 180, 270][Math.floor(parent.index / 4) % 4]
                        mouth: [0.08, 0.32, 0.78][Math.floor(parent.index / 16)]
                    }
                }
            }
        }
        Grid {
            id: ghosts
            y: 384
            width: 512
            height: 384
            columns: 8
            Repeater {
                model: 48
                Item {
                    required property int index
                    width: 64
                    height: 64
                    PacmanGhost {
                        anchors.centerIn: parent
                        width: parent.index % 2 === 0 ? 22 : 32
                        height: width
                        pixelStyle: Math.floor(parent.index / 2) % 2 === 0
                        phase: [0, 0.3, 0.6][Math.floor(parent.index / 16)]
                        lookX: [1, 0, -1, 0][Math.floor(parent.index / 4) % 4]
                        lookY: [0, 1, 0, -1][Math.floor(parent.index / 4) % 4]
                    }
                }
            }
        }
        Grid {
            id: empties
            y: 768
            width: 512
            height: 128
            columns: 8
            Repeater {
                model: 12
                Item {
                    required property int index
                    width: 64
                    height: 64
                    PacmanPellet {
                        anchors.centerIn: parent
                        width: parent.index % 2 === 0 ? 22 : 32
                        height: width
                        pixelStyle: Math.floor(parent.index / 2) % 2 === 0
                        phase: [0, 0.25, 0.5][Math.floor(parent.index / 4)]
                    }
                }
            }
        }
    }
    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 500
        running: true
        onTriggered: samples.grabToImage(result => {
            const pacmanSaved = result.saveToFile(Quickshell.env("PACMAN_RENDER_CAPTURE"));
            ghosts.grabToImage(ghostResult => {
                const ghostSaved = ghostResult.saveToFile(Quickshell.env("GHOST_RENDER_CAPTURE"));
                empties.grabToImage(emptyResult => {
                    if (pacmanSaved && ghostSaved && emptyResult.saveToFile(Quickshell.env("EMPTY_RENDER_CAPTURE")))
                        console.log("PACMAN_RENDER_PASS");
                    else console.error("PACMAN_FAIL: could not save sprite rendering");
                    finish.running = true;
                });
            });
        })
    }
}
