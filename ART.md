# Trading terminal

![Trading terminal concept and two approximate side views](art/terminal.png)

From the factory view, players should immediately see where iron goes in and copper comes out. The orange lane feeds the crane. The teal lane leaves the warehouse. Floor arrows reinforce the direction without relying on color. A satellite dish distinguishes the terminal from nearby furnaces.

## From sketch to in-game building

1. **ImageGen concept.** Establish the silhouette, materials and palette. Treat side views as approximate references.
2. **Blender blockout.** Start with a 5 × 5 tile footprint. Check belt routing and inserter reach. Model the shell, grab, dish and cargo separately. Simplify railings if they disappear at gameplay scale.
3. **Sprite rendering.** Use one scene with fixed lighting and camera. Render the building, shadow and lights in separate layers. Start with a static building and a status light. Later, animate the crane picking up a load and returning empty.
4. **In-game checks.** Test readability by day, by night and in a crowded factory. Match the collision box to the footprint. If separate ports need helper entities, test blueprints, rotation and deconstruction first.

[Browse the first sprite pack and interface proposal](art/exchange/). The [terminal](screenshots/terminal.png) and [credit icon](screenshots/market.png) are now visible in game. Geometry, animation and inventory connections are still open.
