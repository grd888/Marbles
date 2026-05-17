# Marbles

A tilt-controlled iOS marble matching game built with SpriteKit.

## Gameplay

The screen fills with coloured marbles (blue, green, purple, red, yellow) that roll around under physics simulation. Tilt the device to control gravity and move the marbles around the play area. Tap a marble to detect a connected cluster of same-coloured marbles touching it — if the cluster contains more than 3 marbles, they explode and you score points.

- Scoring is exponential: `2^min(clusterSize, 16)` — larger clusters are dramatically more valuable.
- Clusters of 5 or more trigger an "OMG" celebration overlay.

## Tech Stack

- **Language:** Swift
- **Engine:** SpriteKit + SKPhysics
- **Input:** CoreMotion (accelerometer-driven gravity)
- **Effects:** SKShader (animated background), SKEmitterNode (explosion particles)
- **Platform:** iOS

## Project Structure

```
Marbles/
├── AppDelegate.swift          App lifecycle
├── SceneDelegate.swift        Scene lifecycle
├── GameViewController.swift   Hosts the SKView
├── GameScene.swift            Core gameplay (physics, matching, scoring)
├── GameScene.sks              Scene layout
├── Actions.sks                SpriteKit action definitions
├── Explosion.sks              Particle emitter for matched-marble explosions
├── Background.fsh             Fragment shader for the animated background
├── Assets.xcassets            Marble textures, checkerboard, "omg" sprite
└── Base.lproj/                Storyboards & launch screen
```

## Building & Running

1. Open `Marbles.xcodeproj` in Xcode.
2. Select an iOS device or simulator target.
3. Build and run (`⌘R`).

> Tilt controls require a physical device — the simulator has no accelerometer.

## Status

Personal / hobby project.