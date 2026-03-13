# RAM Watch Template

Use this file while tracing the ROM in an emulator debugger.

## Boot / System

| Address | Name | Evidence | Notes |
| --- | --- | --- | --- |
| `0xC000` | `ram_boot_flag?` | Boot code writes here from `0x0069` path | Confirm meaning |
| `0xFFFB` | `ram_vdp_shadow_0?` | Written during early init | Confirm VDP role |
| `0xFFFC` | `ram_vdp_shadow_1?` | Written during early init | Confirm VDP role |
| `0xFFFD` | `ram_vdp_shadow_2?` | Written during early init | Confirm VDP role |
| `0xC090` | `ram_main_state` | Top-level dispatch at `0x00E7`; values `0,1,2,4,5` observed in code | High priority |
| `0xC091` | `ram_substate` | Secondary dispatch and UI/object gating | High priority |
| `0xC096` | `ram_frame_semaphore` | Set in main thread and cleared in IRQ path | Should toggle every frame |
| `0xC097` | `ram_input_hold_1` | Updated by `sub_02B9` from port `0xDC` | Verify controller bit layout |
| `0xC098` | `ram_input_edge_1` | Updated by `sub_02B9` | Likely pressed-this-frame mask |
| `0xC106` | `ram_camera_or_world_x_tile` | Compared to gameplay bounds and copied into render helpers | Track while walking |
| `0xC107` | `ram_camera_or_world_x_tile_shifted` | Derived from `0xC106`, used by sprite upload helpers | Confirm relation |
| `0xC111` | `ram_player_screen_y?` | Used by `sub_19F5` sprite upload path | Verify against jump |
| `0xC112` | `ram_player_screen_x?` | Used by `sub_19F5` sprite upload path | Verify against walking |
| `0xC400` | `ram_player_object` | `sub_1022` updates with `IY=0xC400` | Map field layout |
| `0xC401` | `ram_player_action_state` | Secondary dispatch inside player logic | Capture state values |
| `0xC407` | `ram_player_world_x?` | Read for collision and copied into spawn/UI helpers | High priority |
| `0xC40A` | `ram_player_world_y?` | Read for collision and camera checks | High priority |
| `0xC413` | `ram_player_vertical_delta_lo?` | Applied by `sub_1962` and jump/fall helpers | Track sign and units |
| `0xC414` | `ram_player_vertical_delta_hi?` | Paired with `0xC413` | Track sign and units |
| `0xC0A0` | `ram_async_event_flag?` | Set and cleared by `0x503A` | Check if VBlank/NMI handshake |
| `0xC254` | `ram_system_status?` | Read by `0x503A` | Unknown system-level state |

## Gameplay

| Address | Name | Evidence | Notes |
| --- | --- | --- | --- |
| `TBD` | `ram_player_x?` |  |  |
| `TBD` | `ram_player_y?` |  |  |
| `TBD` | `ram_scroll_x?` |  |  |
| `TBD` | `ram_hp?` |  |  |
| `TBD` | `ram_gold?` |  |  |
