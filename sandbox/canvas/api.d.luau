declare canvas: {
    --- Width of the canvas, in canvas units.
    width: number,
    --- Height of the canvas, in canvas units.
    height: number,

    --- Fills the canvas with `color`, and discards earlier drawing.
    clear: (color: string?) -> (),

    --- Draws a line from (`x1`, `y1`) to (`x2`, `y2`).
    line: (
        x1: number, y1: number, x2: number, y2: number,
        color: string?, width: number?
    ) -> (),

    --- Fills the rectangle with the top left corner (`x`, `y`).
    rect: (
        x: number, y: number, width: number, height: number,
        color: string?
    ) -> (),

    --- Fills the circle with the center (`x`, `y`).
    circle: (x: number, y: number, radius: number, color: string?) -> (),

    --- Draws the outline of the circle with the center (`x`, `y`).
    ring: (
        x: number, y: number, radius: number,
        color: string?, width: number?
    ) -> (),

    --- Draws lines from point to point. `points` holds the x and the y
    --- of each point in turn: { x1, y1, x2, y2, ... }.
    polyline: (points: { number }, color: string?, width: number?) -> (),

    --- Fills the convex polygon with the corners `points`, which holds
    --- the x and the y of each corner in turn.
    polygon: (points: { number }, color: string?) -> (),

    --- Draws `text` with its top left corner at (`x`, `y`).
    text: (
        x: number, y: number, text: string,
        color: string?, size: number?
    ) -> (),

    --- Returns a color for a hue in degrees, and a saturation, a
    --- lightness, and an opacity from 0 to 1. A color is `#rrggbb`,
    --- `#rrggbbaa`, or a name such as `red`.
    hsl: (
        hue: number, saturation: number, lightness: number,
        alpha: number?
    ) -> string,

    --- Animates the canvas: the host calls `frame` before each repaint,
    --- with the seconds since the animation began and since the frame
    --- before. Each call spends gas from the budget of the run, and the
    --- animation stops when the budget is spent.
    animate: (frame: (time: number, delta: number) -> ()) -> (),
}
