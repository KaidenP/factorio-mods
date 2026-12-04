local fnRegGet
local fnRegGetName
local fnRegRegister
do
  local FnReg = require("scripts.kgui.fn-registry")
  fnRegGet = FnReg.get
  fnRegGetName = FnReg.get_name
  fnRegRegister = FnReg.register
end

---@class KGui
local KGui = {}


---@class BaseView
---@field class_name string

---@alias BindingBuilders { model?: AnyBasic, [integer]: BindingBuilder }

---@class (exact) GuiBuilder
---@field add_param LuaGuiElement.add_param
---@field style_mods? LuaStyle
---@field elem_mods? LuaGuiElement
---@field children? GuiBuilder[]


---@class (exact) BindingBuilder
---@field bind_to? ReactiveBase,
---@field prop_changed_handler? string|r_event_handler_for_gui_fn
---@field gui_event_handler? string|{ [1]: defines.events, [2]: (fun(event: EventData): AnyBasic) }


local BINDINGS_TAG = "kgui_bindings"

---@param gui_class BaseView
function KGui.register_from(gui_class)
  for key, value in pairs(gui_class) do
    if type(value) == "function" and type(key) == "string" and Utils.startswith(key, "kgui_") then
      fnRegRegister(gui_class.class_name, key, value)
    end
  end
end

---@param elem LuaGuiElement
---@param elems table<string, LuaGuiElement>
local function reg_elems(elem, elems)
  GuiElemBindings.get(elem).reg_elems = elems
end


---@param elem LuaGuiElement
---@return table<string, LuaGuiElement>
function KGui.get_elems(elem)
  local player_index = elem.player_index

  local elems = GuiElemBindings.get(player_index, elem.index).reg_elems
  while not elems do
    elem = elem.parent

    -- If elem is nil then we reached the top and that is very bad, just crash anyway
    ---@cast elem -?
    elems = GuiElemBindings.get(player_index, elem.index).reg_elems
  end
  return elems
end

---@param parent LuaGuiElement
---@param builder GuiBuilder
---@param elems? table<string, LuaGuiElement>
---@return LuaGuiElement
function KGui.build(parent, builder, elems)
  local is_root = false
  if not elems then
    is_root = true
    elems = {}
  end

  local elem = parent.add(builder.add_param)

  if builder.add_param.name then
    elems[builder.add_param.name] = elem
  end

  if builder.style_mods then
    for style_key, style_mod in pairs(builder.style_mods) do
      elem.style[style_key] = style_mod
    end
  end

  if builder.elem_mods then
    for elem_key, elem_mod in pairs(builder.elem_mods) do
      elem[elem_key] = elem_mod
    end
  end

  if builder.children then
    for _, child in ipairs(builder.children) do
      KGui.build(elem, child, elems)
    end
  end

  if (is_root) and next(elems) then
    reg_elems(elem, elems)
  end

  return elem
end

---@param defs table<string, string>
---@param prefix string
function KGui.generate_defs_names(defs, prefix)
  for name, _ in pairs(defs) do
    defs[name] = prefix .. "_" .. name
  end
end

---@param elem LuaGuiElement
local function recursive_cleanup(elem)
  for _, child in ipairs(elem.children) do
    recursive_cleanup(child)
  end

  GuiElemBindings.clear_for(elem)
end

---@param elem LuaGuiElement
function KGui.destroy_elem(elem)
  recursive_cleanup(elem)
  elem.destroy()
end

---@param elem LuaGuiElement
---@param binding_builders BindingBuilders
function KGui.make_bindings(elem, binding_builders)
  local elem_index = elem.index
  local bindings = GuiElemBindings.get(elem.player_index, elem_index)
  local tags_bindings = {}
  bindings.model = binding_builders.model
  for builder_index, binding_builder in ipairs(binding_builders) do
    local gui_event_handler = binding_builder.gui_event_handler
    local prop_changed_handler = binding_builder.prop_changed_handler
    assert(gui_event_handler or prop_changed_handler)
    if binding_builder.bind_to then
      if not bindings.reactives then
        bindings.reactives = {}
      end
      local already_binded = bindings.reactives[builder_index]
      if already_binded and already_binded ~= binding_builder.bind_to then
        already_binded:unbind_gui_elem()
      end
      bindings.reactives[builder_index] = binding_builder.bind_to
    end

    if gui_event_handler then
      assert(not binding_builder.bind_to or binding_builder.bind_to._class_ == "RProperty",
        "'bind_to' with 'gui_event_handler' supported only to RProperty")

      if type(gui_event_handler) == "string" then
        gui_event_handler = KGui.gui_event_handlers.get_auto_handler(elem.type, gui_event_handler)
      end
      -- Factorio is mad.
      -- If LuaGuiElement.tags table contains array-like key sequence {1,2,3,...} then it saves it with numeric keys
      -- But otherwise it converts 'number's to 'string's
      -- So let's convert 'number' to 'string' by ourselves to avoid this UB
      tags_bindings[tostring(gui_event_handler[1])] = {
        gui_event_binding_index = builder_index,
        gui_event_handler = fnRegGetName(gui_event_handler[2])
      }
    end

    if prop_changed_handler then
      assert(binding_builder.bind_to, "'bind_to' must be present when using 'prop_changed_handler'!")
      if type(prop_changed_handler) == "string" then
        prop_changed_handler = KGui.prop_changed_handlers.get_auto_handler(elem.type, prop_changed_handler)
      end
      binding_builder.bind_to:bind_gui_elem(elem, prop_changed_handler)
    end
  end

  local tags = elem.tags
  if not tags[script.mod_name] then
    tags[script.mod_name] = {}
  end
  tags[script.mod_name][BINDINGS_TAG] = tags_bindings
  elem.tags = tags
end

---@param event EventData
---@param tags AnyBasic
function KGui.handle_event(event, tags)
  local tags_bindings = tags[BINDINGS_TAG]
  if not tags_bindings then
    return
  end
  -- Just set to any gui event to please the type checking
  ---@cast event EventData.on_gui_click
  local tag_binding = tags_bindings[tostring(event.name)]
  if tag_binding then
    local elem = event.element
    local bindings = GuiElemBindings.get(event.player_index, elem.index)
    local gui_event_handler = fnRegGet(tag_binding.gui_event_handler)
    local model = bindings.model
    local use_value, new_value = gui_event_handler(event, model)
    if use_value then
      local reactive = bindings.reactives[tag_binding.gui_event_binding_index]
      if reactive._class_ == "RProperty" then
        ---@cast reactive RProperty
        reactive:set(new_value, true)
      else
        error("You can't set anything on ReactiveBase other than RProperty!")
      end
    end
  end
end

KGui.gui_event_handlers = require("scripts.kgui.gui-event-handlers")
KGui.register_from(KGui.gui_event_handlers)

KGui.prop_changed_handlers = require("scripts.kgui.prop-changed-handlers")
KGui.register_from(KGui.prop_changed_handlers)

return KGui
