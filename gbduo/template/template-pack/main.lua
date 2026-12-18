-- Template companion pack script.
-- This is an original example written for this repository's format spec.
-- It is not matched to any real game (the manifest's game code is "XXXX").
--
-- update(ui) runs several times a second while the pack is on the lower
-- screen. It reads game memory through the mem.* API and returns the
-- values the layout binds to. `ui` carries the layout's current state
-- (current page, tab, input text), so a pack can also switch pages by
-- returning a `ui` entry, e.g. return { ui = { navigate = "detail" } }.

function update(ui)
    return {
        exampleByte = mem.u8(0x02000000),
    }
end

-- Tap actions: layout buttons call these with onClick { "call": "name" }.
-- An action may return UI actions of the same shape as onClick values,
-- e.g. { navigate = "detail" } or { set = { key = "value" } }.
actions = {}

function actions.showDetail()
    return { navigate = "detail" }
end
