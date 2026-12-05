--- @since 26.9.1
-- Joshuto-like frame: one plain outer border, no per-pane box.
-- Based on yazi-rs/plugins:full-border (MIT).

local function set(border, opts)
  opts = opts or {}
  local set = opts.set or "plain"
  if th.input.border_set then
    border:set(set)
  else
    border:type(set == "rounded" and ui.Border.ROUNDED or ui.Border.PLAIN)
  end
  return border
end

local function setup(_, opts)
  local old_build = Tab.build

  Tab.build = function(self, ...)
    local c = self._chunks
    self._chunks = {
      c[1]:pad(ui.Pad.y(1)),
      c[2]:pad(ui.Pad.y(1)),
      c[3]:pad(ui.Pad.y(1)),
    }

    local style = th.mgr.border_style
    self._base = ya.list_merge(self._base or {}, {
      set(ui.Border(ui.Edge.ALL):area(self._area), opts):style(style):merge(),
    })

    old_build(self, ...)
  end
end

return { setup = setup }
