# Endless Highway — Unity 3D prototype

A Unity/C# prototype with one player sports car, a third-person chase camera, a straight highway, and houses on both sides. No opponent cars or traffic are spawned.

## Setup
1. Create a Unity 2022.3 LTS 3D project.
2. Copy the Assets/Scripts folder into the project.
3. Create an empty GameObject named GameBootstrap and attach HighwayGameBootstrap.cs.
4. Add a camera object and attach ChaseCamera.cs, then assign the player car as Target. (The bootstrap creates and assigns this camera automatically.)
5. Switch the Build Profile to Android and build an APK.

The scene is generated from Unity primitives at runtime, so no paid assets are required. This folder contains Unity source code, not a compiled APK. Building an APK requires Unity Editor with Android Build Support and a configured Unity build environment/license.