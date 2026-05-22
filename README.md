# AI Godot Training Arena

Godot 4 starter project for generating lightweight reinforcement-learning style observations from a 2D navigation arena.

## What It Does

- Spawns autonomous agents, obstacles, and moving targets.
- Emits JSONL observations with position, velocity, distance-to-goal, collision state, and reward.
- Draws the simulation using native Godot `Node2D` logic.
- Keeps the simulation deterministic through a configurable seed.

## Run

1. Install Godot 4.x.
2. Open this folder as a Godot project.
3. Run the `AIArena` main scene.
4. Telemetry is written to `user://godot_ai_observations.jsonl`.

## Why This Helps AI Training

The arena is intentionally simple: it creates clean state-action-reward records that can be used for behavior cloning, reward shaping, curriculum experiments, or synthetic data generation before moving to a larger 3D environment.

