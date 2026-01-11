# C API Surface

**Document Version:** 1.0.0  
**Last Updated:** 2026-01-11  
**Author:** Team Gamma  
**Status:** 🔒 Wave 1-2 Frozen Interface

---

## Overview

This document enumerates all C API functions and types consumed by the Swift macOS frontend from `include/ghostty.h`.
It serves as the contract between Team Beta (core library) and Team Gamma (frontend) to ensure interface stability.

**Source of truth:**
- `include/ghostty.h` for declarations
- `macos/Sources/**/*.swift` for Swift usage

## Status Legend

| Status | Meaning |
|--------|---------|
| 🔒 **Frozen** | Wave 1-2 immutable - signature cannot change |
| 🔵 **Stable** | Can be modified with notification to Gamma |
| ⚠️ **Deprecated** | Scheduled for removal in future wave |

---

## Functions Used by Swift
### Core
| Function | Signature | Status | Swift Usage |
|----------|-----------|--------|-------------|
| `ghostty_cli_try_action` | `void ghostty_cli_try_action(void);` | 🔒 Frozen | App/macOS/main.swift |
| `ghostty_info` | `ghostty_info_s ghostty_info(void);` | 🔒 Frozen | Ghostty/Package.swift |
| `ghostty_init` | `int ghostty_init(uintptr_t, char**);` | 🔒 Frozen | App/iOS/iOSApp.swift, App/macOS/main.swift |
| `ghostty_string_free` | `void ghostty_string_free(ghostty_string_s);` | 🔒 Frozen | Ghostty/Package.swift |

### Config
| Function | Signature | Status | Swift Usage |
|----------|-----------|--------|-------------|
| `ghostty_config_clone` | `ghostty_config_t ghostty_config_clone(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_diagnostics_count` | `uint32_t ghostty_config_diagnostics_count(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_finalize` | `void ghostty_config_finalize(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_free` | `void ghostty_config_free(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_get` | `bool ghostty_config_get(ghostty_config_t, void*, const char*, uintptr_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_get_diagnostic` | `ghostty_diagnostic_s ghostty_config_get_diagnostic(ghostty_config_t, uint32_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_load_cli_args` | `void ghostty_config_load_cli_args(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_load_default_files` | `void ghostty_config_load_default_files(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_load_recursive_files` | `void ghostty_config_load_recursive_files(ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_new` | `ghostty_config_t ghostty_config_new();` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |
| `ghostty_config_open_path` | `ghostty_string_s ghostty_config_open_path(void);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_config_trigger` | `ghostty_input_trigger_s ghostty_config_trigger(ghostty_config_t, const char*, uintptr_t);` | 🔒 Frozen | Ghostty/Ghostty.Config.swift |

### App
| Function | Signature | Status | Swift Usage |
|----------|-----------|--------|-------------|
| `ghostty_app_free` | `void ghostty_app_free(ghostty_app_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_has_global_keybinds` | `bool ghostty_app_has_global_keybinds(ghostty_app_t);` | 🔒 Frozen | App/macOS/AppDelegate.swift |
| `ghostty_app_key` | `bool ghostty_app_key(ghostty_app_t, ghostty_input_key_s);` | 🔒 Frozen | App/macOS/AppDelegate.swift, Features/Global Keybinds/GlobalEventTap.swift |
| `ghostty_app_key_is_binding` | `bool ghostty_app_key_is_binding(ghostty_app_t, ghostty_input_key_s);` | 🔒 Frozen | App/macOS/AppDelegate.swift |
| `ghostty_app_keyboard_changed` | `void ghostty_app_keyboard_changed(ghostty_app_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_needs_confirm_quit` | `bool ghostty_app_needs_confirm_quit(ghostty_app_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_new` | `ghostty_app_t ghostty_app_new(const ghostty_runtime_config_s*, ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_set_color_scheme` | `void ghostty_app_set_color_scheme(ghostty_app_t, ghostty_color_scheme_e);` | 🔒 Frozen | App/macOS/AppDelegate.swift |
| `ghostty_app_set_focus` | `void ghostty_app_set_focus(ghostty_app_t, bool);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_tick` | `void ghostty_app_tick(ghostty_app_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_update_config` | `void ghostty_app_update_config(ghostty_app_t, ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_app_userdata` | `void* ghostty_app_userdata(ghostty_app_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |

### Surface
| Function | Signature | Status | Swift Usage |
|----------|-----------|--------|-------------|
| `ghostty_surface_app` | `ghostty_app_t ghostty_surface_app(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_binding_action` | `bool ghostty_surface_binding_action(ghostty_surface_t, const char*, uintptr_t);` | 🔒 Frozen | Features/Terminal/BaseTerminalController.swift, Ghostty/Ghostty.App.swift, ... |
| `ghostty_surface_complete_clipboard_request` | `void ghostty_surface_complete_clipboard_request(ghostty_surface_t, const char*, void*, bool);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_config_new` | `ghostty_surface_config_s ghostty_surface_config_new();` | 🔒 Frozen | Ghostty/Surface View/SurfaceView.swift |
| `ghostty_surface_free` | `void ghostty_surface_free(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift, Ghostty/Surface View/SurfaceView_UIKit.swift |
| `ghostty_surface_free_text` | `void ghostty_surface_free_text(ghostty_surface_t, ghostty_text_s*);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_has_selection` | `bool ghostty_surface_has_selection(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_ime_point` | `void ghostty_surface_ime_point(ghostty_surface_t, double*, double*, double*, double*);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_inherited_config` | `ghostty_surface_config_s ghostty_surface_inherited_config(ghostty_surface_t, ghostty_surface_context_e);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_inspector` | `ghostty_inspector_t ghostty_surface_inspector(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_key` | `bool ghostty_surface_key(ghostty_surface_t, ghostty_input_key_s);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift, Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_key_is_binding` | `bool ghostty_surface_key_is_binding(ghostty_surface_t, ghostty_input_key_s);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_key_translation_mods` | `ghostty_input_mods_e ghostty_surface_key_translation_mods(ghostty_surface_t, ghostty_input_mods_e);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_mouse_button` | `bool ghostty_surface_mouse_button(ghostty_surface_t, ghostty_input_mouse_state_e, ghostty_input_mouse_button_e, ghostty_input_mods_e);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift, Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_mouse_captured` | `bool ghostty_surface_mouse_captured(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift |
| `ghostty_surface_mouse_pos` | `void ghostty_surface_mouse_pos(ghostty_surface_t, double, double, ghostty_input_mods_e);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift |
| `ghostty_surface_mouse_pressure` | `void ghostty_surface_mouse_pressure(ghostty_surface_t, uint32_t, double);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_mouse_scroll` | `void ghostty_surface_mouse_scroll(ghostty_surface_t, double, double, ghostty_input_scroll_mods_t);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift |
| `ghostty_surface_needs_confirm_quit` | `bool ghostty_surface_needs_confirm_quit(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_new` | `ghostty_surface_t ghostty_surface_new(ghostty_app_t, const ghostty_surface_config_s*);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift, Ghostty/Surface View/SurfaceView_UIKit.swift |
| `ghostty_surface_preedit` | `void ghostty_surface_preedit(ghostty_surface_t, const char*, uintptr_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_process_exited` | `bool ghostty_surface_process_exited(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_quicklook_font` | `void* ghostty_surface_quicklook_font(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_quicklook_word` | `bool ghostty_surface_quicklook_word(ghostty_surface_t, ghostty_text_s*);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_read_selection` | `bool ghostty_surface_read_selection(ghostty_surface_t, ghostty_text_s*);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_read_text` | `bool ghostty_surface_read_text(ghostty_surface_t, ghostty_selection_s, ghostty_text_s*);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_request_close` | `void ghostty_surface_request_close(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_set_color_scheme` | `void ghostty_surface_set_color_scheme(ghostty_surface_t, ghostty_color_scheme_e);` | 🔒 Frozen | Features/Terminal/BaseTerminalController.swift |
| `ghostty_surface_set_content_scale` | `void ghostty_surface_set_content_scale(ghostty_surface_t, double, double);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift, Ghostty/Surface View/SurfaceView_UIKit.swift |
| `ghostty_surface_set_display_id` | `void ghostty_surface_set_display_id(ghostty_surface_t, uint32_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_set_focus` | `void ghostty_surface_set_focus(ghostty_surface_t, bool);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift, Ghostty/Surface View/SurfaceView_UIKit.swift |
| `ghostty_surface_set_occlusion` | `void ghostty_surface_set_occlusion(ghostty_surface_t, bool);` | 🔒 Frozen | Features/Terminal/BaseTerminalController.swift |
| `ghostty_surface_set_size` | `void ghostty_surface_set_size(ghostty_surface_t, uint32_t, uint32_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift, Ghostty/Surface View/SurfaceView_UIKit.swift |
| `ghostty_surface_size` | `ghostty_surface_size_s ghostty_surface_size(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift, Ghostty/Surface View/SurfaceView_UIKit.swift |
| `ghostty_surface_split` | `void ghostty_surface_split(ghostty_surface_t, ghostty_action_split_direction_e);` | 🔒 Frozen | Ghostty/Ghostty.App.swift, Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_split_equalize` | `void ghostty_surface_split_equalize(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_split_focus` | `void ghostty_surface_split_focus(ghostty_surface_t, ghostty_action_goto_split_e);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_split_resize` | `void ghostty_surface_split_resize(ghostty_surface_t, ghostty_action_resize_split_direction_e, uint16_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_text` | `void ghostty_surface_text(ghostty_surface_t, const char*, uintptr_t);` | 🔒 Frozen | Ghostty/Ghostty.Surface.swift, Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_surface_update_config` | `void ghostty_surface_update_config(ghostty_surface_t, ghostty_config_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |
| `ghostty_surface_userdata` | `void* ghostty_surface_userdata(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Ghostty.App.swift |

### Inspector
| Function | Signature | Status | Swift Usage |
|----------|-----------|--------|-------------|
| `ghostty_inspector_free` | `void ghostty_inspector_free(ghostty_surface_t);` | 🔒 Frozen | Ghostty/Surface View/SurfaceView_AppKit.swift |
| `ghostty_inspector_key` | `void ghostty_inspector_key(ghostty_inspector_t, ghostty_input_action_e, ghostty_input_key_e, ghostty_input_mods_e);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_metal_init` | `bool ghostty_inspector_metal_init(ghostty_inspector_t, void*);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_metal_render` | `void ghostty_inspector_metal_render(ghostty_inspector_t, void*, void*);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_mouse_button` | `void ghostty_inspector_mouse_button(ghostty_inspector_t, ghostty_input_mouse_state_e, ghostty_input_mouse_button_e, ghostty_input_mods_e);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_mouse_pos` | `void ghostty_inspector_mouse_pos(ghostty_inspector_t, double, double);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_mouse_scroll` | `void ghostty_inspector_mouse_scroll(ghostty_inspector_t, double, double, ghostty_input_scroll_mods_t);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_set_content_scale` | `void ghostty_inspector_set_content_scale(ghostty_inspector_t, double, double);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_set_focus` | `void ghostty_inspector_set_focus(ghostty_inspector_t, bool);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_set_size` | `void ghostty_inspector_set_size(ghostty_inspector_t, uint32_t, uint32_t);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |
| `ghostty_inspector_text` | `void ghostty_inspector_text(ghostty_inspector_t, const char*);` | 🔒 Frozen | Ghostty/Surface View/InspectorView.swift |

### Window/Runtime
| Function | Signature | Status | Swift Usage |
|----------|-----------|--------|-------------|
| `ghostty_set_window_background_blur` | `void ghostty_set_window_background_blur(ghostty_app_t, void*);` | 🔒 Frozen | Features/QuickTerminal/QuickTerminalController.swift, Features/Terminal/Window Styles/TerminalWindow.swift |

## Functions Declared but Not Used by Swift
| Function | Signature | Status | Notes |
|----------|-----------|--------|-------|
| `ghostty_app_open_config` | `void ghostty_app_open_config(ghostty_app_t);` | 🔵 Stable | Not referenced in macos/Sources |
| `ghostty_benchmark_cli` | `bool ghostty_benchmark_cli(const char*, const char*);` | 🔵 Stable | Not referenced in macos/Sources |
| `ghostty_inspector_metal_shutdown` | `bool ghostty_inspector_metal_shutdown(ghostty_inspector_t);` | 🔵 Stable | Not referenced in macos/Sources |
| `ghostty_surface_draw` | `void ghostty_surface_draw(ghostty_surface_t);` | 🔵 Stable | Not referenced in macos/Sources |
| `ghostty_surface_refresh` | `void ghostty_surface_refresh(ghostty_surface_t);` | 🔵 Stable | Not referenced in macos/Sources |
| `ghostty_translate` | `const char* ghostty_translate(const char*);` | 🔵 Stable | Not referenced in macos/Sources |

---

## Types Used by Swift

All listed types are part of the frozen C API surface for Wave 1-2.

### Action types
- `ghostty_action_cell_size_s`
- `ghostty_action_close_tab_mode_e`
- `ghostty_action_color_change_s`
- `ghostty_action_config_change_s`
- `ghostty_action_desktop_notification_s`
- `ghostty_action_float_window_e`
- `ghostty_action_fullscreen_e`
- `ghostty_action_goto_split_e`
- `ghostty_action_goto_tab_e`
- `ghostty_action_goto_window_e`
- `ghostty_action_initial_size_s`
- `ghostty_action_inspector_e`
- `ghostty_action_key_sequence_s`
- `ghostty_action_key_table_s`
- `ghostty_action_mouse_over_link_s`
- `ghostty_action_mouse_shape_e`
- `ghostty_action_mouse_visibility_e`
- `ghostty_action_move_tab_s`
- `ghostty_action_open_url_kind_e`
- `ghostty_action_open_url_s`
- `ghostty_action_progress_report_s`
- `ghostty_action_progress_report_state_e`
- `ghostty_action_prompt_title_e`
- `ghostty_action_pwd_s`
- `ghostty_action_readonly_e`
- `ghostty_action_reload_config_s`
- `ghostty_action_renderer_health_e`
- `ghostty_action_resize_split_direction_e`
- `ghostty_action_resize_split_s`
- `ghostty_action_s`
- `ghostty_action_scrollbar_s`
- `ghostty_action_search_selected_s`
- `ghostty_action_search_total_s`
- `ghostty_action_secure_input_e`
- `ghostty_action_set_title_s`
- `ghostty_action_split_direction_e`
- `ghostty_action_start_search_s`

### App types
- `ghostty_app_t`

### Clipboard types
- `ghostty_clipboard_content_s`
- `ghostty_clipboard_e`
- `ghostty_clipboard_request_e`

### Color types
- `ghostty_color_scheme_e`

### Config types
- `ghostty_config_color_list_s`
- `ghostty_config_color_s`
- `ghostty_config_command_list_s`
- `ghostty_config_quick_terminal_size_s`
- `ghostty_config_t`

### Input types
- `ghostty_input_action_e`
- `ghostty_input_key_e`
- `ghostty_input_key_s`
- `ghostty_input_mods_e`
- `ghostty_input_mouse_button_e`
- `ghostty_input_mouse_momentum_e`
- `ghostty_input_mouse_state_e`
- `ghostty_input_scroll_mods_t`
- `ghostty_input_trigger_s`

### Inspector types
- `ghostty_inspector_t`

### Other types
- `ghostty_build_mode_e`
- `ghostty_command_s`
- `ghostty_env_var_s`
- `ghostty_point_s`
- `ghostty_quick_terminal_size_s`
- `ghostty_runtime_config_s`
- `ghostty_selection_s`
- `ghostty_string_s`
- `ghostty_target_s`
- `ghostty_text_s`

### Platform types
- `ghostty_platform_ios_s`
- `ghostty_platform_macos_s`
- `ghostty_platform_u`

### Surface types
- `ghostty_surface_config_s`
- `ghostty_surface_context_e`
- `ghostty_surface_size_s`
- `ghostty_surface_t`
