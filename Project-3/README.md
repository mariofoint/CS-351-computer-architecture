# Project 3: Procedural WebGL Shapes

Three WebGL 2 pages that generate geometry inside the vertex shader. No vertex data is sent to the GPU: each position is calculated from `gl_VertexID`.

| Page | Shape | Draw mode |
|---|---|---|
| [`triangle.html`](triangle.html) | Wireframe triangle | `LINE_LOOP` |
| [`circle.html`](circle.html) | Filled 12-sided polygon | `TRIANGLE_FAN` |
| [`star.html`](star.html) | Rotating five-pointed star with a shaded center | `TRIANGLE_FAN` |

## How it works

- **Polygon:** each vertex sits on a unit circle at angle `2π * gl_VertexID / N`.
- **Star:** the first vertex is the center, and the rest alternate between an outer radius of 1.0 and an inner radius of 0.4. A time uniform rotates the shape, and the radius sets the brightness.

## Run it

Clone the repository and open any of the pages in a browser that supports WebGL 2.
