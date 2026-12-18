# Design

## Context

Builds on the code from `add-core-game`. The web build uses the Compatibility renderer.

## Goals / Non-Goals

**Goals:** dropping in a `.glb` needs no code change.

**Non-Goals:** making the Giant model, attack choreography, sound.

## Decisions

### Triplanar textures
Walls are one `MultiMesh` of scaled boxes, so ordinary UVs would stretch. World-space triplanar mapping keeps one stone size. Alternative: a mesh per wall length, which gives up the single draw call.

### Archway built from boxes
While a door is open, its wall is replaced by two piers and a row of thin slices above a semicircle. The same boxes serve rendering, collision and sight, so what the player sees is what blocks. Alternative: a modelled arch or CSG, which would need separate collision and sight shapes.

### Giant model
`giant.glb` is scaled so its bounds match the configured height, with its feet at the origin. A manual scale in the config covers rigged models whose mesh bounds are misleading. Animation names are set in the config, falling back to names containing `walk`, `idle` or `attack`; walk playback is scaled to the Giant's speed. The current model is a Meshy export using `Casual_Walk`, `Alert` and `Angry_Ground_Stomp_2`.

## Risks / Trade-offs

- A wide model clips walls in 4 m corridors → ask for arms close to the body.
- Textures and a detailed model slow the web load → 1K textures; aim for 20–40k triangles.
