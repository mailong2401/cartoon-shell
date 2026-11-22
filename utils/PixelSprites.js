.pragma library

// Draw whole cells only: outlines and silhouettes share a 16x16 pixel grid.
function mask(ctx, test, fill, outline) {
    for (let y = 0; y < 16; y++) {
        for (let x = 0; x < 16; x++) {
            if (!test(x, y)) continue;
            const edge = !test(x - 1, y) || !test(x + 1, y)
                || !test(x, y - 1) || !test(x, y + 1);
            ctx.fillStyle = edge ? outline : fill;
            ctx.fillRect(x, y, 1, 1);
        }
    }
}

function pacman(ctx, mouth, fill, outline) {
    const opening = mouth < 0.18 ? 0 : mouth < 0.5 ? 0.4 : 0.75;
    mask(ctx, function(x, y) {
        const dx = x - 7.5, dy = y - 7.5;
        return dx * dx + dy * dy <= 52
            && !(opening > 0 && dx >= 0 && Math.abs(dy) <= dx * opening);
    }, fill, outline);
    ctx.fillStyle = outline;
    ctx.fillRect(8, 4, 1, 1);
}

function ghost(ctx, frame, gazeX, gazeY, fill, outline) {
    mask(ctx, function(x, y) {
        if (x < 1 || x > 14 || y < 1 || y > 14) return false;
        if (y < 8) return (x - 7.5) * (x - 7.5) + (y - 8) * (y - 8) <= 49;
        return y < 14 || (Math.floor((x - 1) / 2) + frame) % 2 === 0;
    }, fill, outline);
    for (const x of [4, 10]) {
        ctx.fillStyle = "#ffffff";
        ctx.fillRect(x - 1, 5, 3, 4);
        ctx.fillStyle = outline;
        ctx.fillRect(x + Math.round(gazeX), 6 + Math.round(gazeY), 1, 2);
    }
}

function pellet(ctx, pulse, hover) {
    const haloRadius = 6.5 + pulse * 0.7;
    const coreRadius = 5 + pulse * 0.9 + hover * 0.2;
    const circle = function(radius) {
        return function(x, y) {
            return (x - 7.5) * (x - 7.5) + (y - 7.5) * (y - 7.5) <= radius * radius;
        };
    };
    ctx.globalAlpha = 0.28 + pulse * 0.15;
    mask(ctx, circle(haloRadius), "transparent", "#ffce50");
    ctx.globalAlpha = 1;
    mask(ctx, circle(coreRadius), "#ffce50", "#242521");
}
