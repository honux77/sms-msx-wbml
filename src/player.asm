player_update:
            ld a, (RAM_FRAME_COUNTER)
            inc a
            ld (RAM_FRAME_COUNTER), a
            call player_update_invulnerability

            ld a, (RAM_TRIGGER_EDGE)
            or a
            jr z, player_check_left
            ld a, PLAYER_ACTION_TRIGGER
            ld (RAM_PLAYER_ACTION), a
            ld a, ACTION_TICKS_TRIGGER
            ld (RAM_PLAYER_TIMER), a
            call player_start_attack

player_check_left:
            ld a, (RAM_STICK)
            cp 7
            jr z, player_move_left
            cp 6
            jr z, player_move_left
            cp 8
            jr z, player_move_left
            cp 3
            jr z, player_check_right
            cp 2
            jr z, player_check_right
            cp 4
            jr z, player_check_right
            jr player_update_vertical

player_move_left:
            call player_set_left_facing
            ld a, (RAM_PLAYER_X)
            or a
            jr nz, player_try_move_left
            call stage_try_retreat
            jp c, player_update_trigger
            jr player_update_vertical

player_try_move_left:
            ld b, a
            call player_check_left_collision
            jr c, player_update_vertical
            ld a, b
            dec a
            ld (RAM_PLAYER_X), a
            jr player_update_vertical

player_check_right:
            call player_set_right_facing
            ld a, (RAM_PLAYER_X)
            cp SCREEN_PIXELS_X - 8
            jr nz, player_try_move_right
            call stage_try_advance
            jp c, player_update_trigger
            jr player_update_vertical

player_try_move_right:
            ld b, a
            call player_check_right_collision
            jr c, player_update_vertical
            ld a, b
            inc a
            ld (RAM_PLAYER_X), a
            jr player_update_vertical

player_update_vertical:
            ld a, (RAM_PLAYER_FLAGS)
            and PLAYER_FLAG_GROUNDED
            jr z, player_apply_gravity

            ld a, (RAM_JUMP_EDGE)
            or a
            jr nz, player_start_jump
            call player_check_ground_collision
            jr c, player_update_trigger
            ld a, (RAM_PLAYER_FLAGS)
            and $FE
            ld (RAM_PLAYER_FLAGS), a
            jr player_apply_gravity

player_start_jump:
            ld a, PLAYER_JUMP_VELOCITY
            ld (RAM_PLAYER_VY), a
            ld a, (RAM_PLAYER_FLAGS)
            and $FE
            ld (RAM_PLAYER_FLAGS), a

player_apply_gravity:
            ld a, (RAM_PLAYER_VY)
            cp PLAYER_MAX_FALL
            jr z, player_apply_velocity
            add a, PLAYER_GRAVITY
            ld (RAM_PLAYER_VY), a

player_apply_velocity:
            ld a, (RAM_PLAYER_VY)
            bit 7, a
            jr z, player_apply_fall_velocity

            ld b, a
            ld a, (RAM_PLAYER_Y)
            add a, b
            ld (RAM_PLAYER_Y), a

            ld a, (RAM_PLAYER_VY)
            jr player_check_ceiling

player_apply_fall_velocity:
            ld b, a
player_fall_step:
            ld a, b
            or a
            jr z, player_update_trigger
            ld a, (RAM_PLAYER_Y)
            inc a
            ld (RAM_PLAYER_Y), a
            call player_check_ground_collision
            jr c, player_land_from_fall
            djnz player_fall_step
            jr player_update_trigger

player_land_from_fall:
            xor a
            ld (RAM_PLAYER_VY), a
            ld a, (RAM_PLAYER_FLAGS)
            or PLAYER_FLAG_GROUNDED
            ld (RAM_PLAYER_FLAGS), a
            ld a, PLAYER_ACTION_LAND
            ld (RAM_PLAYER_ACTION), a
            ld a, ACTION_TICKS_LAND
            ld (RAM_PLAYER_TIMER), a
            jr player_update_trigger


player_check_ceiling:
            call player_check_ceiling_collision
            jr nc, player_update_trigger
            xor a
            ld (RAM_PLAYER_VY), a

player_update_trigger:
            call player_update_attack
            call enemy_update
            call enemy2_update
            ld a, (RAM_PLAYER_TIMER)
            or a
            jr z, player_update_action
            dec a
            ld (RAM_PLAYER_TIMER), a
            jr nz, player_force_trigger

player_update_action:
            ld a, (RAM_PLAYER_FLAGS)
            and PLAYER_FLAG_GROUNDED
            jr z, player_action_airborne

            ld a, (RAM_PLAYER_ACTION)
            cp PLAYER_ACTION_LAND
            jr z, player_set_idle

            ld a, (RAM_STICK)
            cp 7
            jr z, player_set_move_action
            cp 6
            jr z, player_set_move_action
            cp 8
            jr z, player_set_move_action
            cp 3
            jr z, player_set_move_action
            cp 2
            jr z, player_set_move_action
            cp 4
            jr z, player_set_move_action
            jp player_set_idle

player_set_move_action:
            ld a, PLAYER_ACTION_MOVE
            ld (RAM_PLAYER_ACTION), a
            ret

player_action_airborne:
            ld a, (RAM_PLAYER_TIMER)
            or a
            jr nz, player_force_trigger

            ld a, (RAM_PLAYER_Y)
            cp SCREEN_PIXELS_Y
            jr c, player_continue_airborne
            call player_respawn
            jp player_set_idle

player_continue_airborne:
            ld a, (RAM_PLAYER_VY)
            bit 7, a
            jr z, player_set_fall_action
            ld a, PLAYER_ACTION_UP
            ld (RAM_PLAYER_ACTION), a
            ret

player_set_fall_action:
            ld a, PLAYER_ACTION_DOWN
            ld (RAM_PLAYER_ACTION), a
            ret

player_force_trigger:
            ld a, (RAM_PLAYER_ACTION)
            cp PLAYER_ACTION_LAND
            jr z, player_force_land
            ld a, PLAYER_ACTION_TRIGGER
            ld (RAM_PLAYER_ACTION), a
            ret

player_force_land:
            ld a, PLAYER_ACTION_LAND
            ld (RAM_PLAYER_ACTION), a
            ret

player_set_idle:
            ld a, PLAYER_ACTION_IDLE
            ld (RAM_PLAYER_ACTION), a
            ret

player_set_left_facing:
            xor a
            ld (RAM_PLAYER_FACING), a
            ret

player_set_right_facing:
            ld a, PLAYER_FACING_RIGHT
            ld (RAM_PLAYER_FACING), a
            ret

player_update_attack:
            ld a, (RAM_ATTACK_ACTIVE)
            or a
            ret z
            ld a, (RAM_ATTACK_TIMER)
            or a
            jr z, player_clear_attack
            dec a
            ld (RAM_ATTACK_TIMER), a
            call player_sync_attack
            ret

player_clear_attack:
            xor a
            ld (RAM_ATTACK_ACTIVE), a
            ld (RAM_ATTACK_TIMER), a
            ret

enemy_update:
            ld a, (RAM_ENEMY_ACTIVE)
            or a
            jr nz, enemy_update_active
            ld a, (RAM_ENEMY_RESPAWN_TIMER)
            or a
            ret z
            dec a
            ld (RAM_ENEMY_RESPAWN_TIMER), a
            ret nz
            ld a, 2
            ld (RAM_STAGE_RESET_TIMER), a
            call spawn_enemy_1
            ret

enemy_update_active:
            ld a, (RAM_ENEMY_HURT_TIMER)
            or a
            jr z, enemy_update_reset_gate
            dec a
            ld (RAM_ENEMY_HURT_TIMER), a

enemy_update_reset_gate:

            ld a, (RAM_STAGE_RESET_TIMER)
            or a
            jr z, enemy_update_live
            dec a
            ld (RAM_STAGE_RESET_TIMER), a
            ret

enemy_update_live:
            call enemy_apply_gravity
            jr nc, enemy_update_contact_only
            call enemy_patrol

enemy_update_contact_only:
            call enemy_check_player_contact

            ld a, (RAM_ENEMY_HURT_TIMER)
            or a
            ret nz

            ld a, (RAM_ATTACK_ACTIVE)
            or a
            ret z

            ld a, (RAM_ATTACK_X)
            ld b, a
            ld a, (RAM_ENEMY_X)
            sub b
            add a, 8
            cp 16
            ret nc

            ld a, (RAM_ATTACK_Y)
            ld b, a
            ld a, (RAM_ENEMY_Y)
            sub b
            add a, 8
            cp 16
            ret nc

            call enemy_take_hit
            ret

enemy_check_player_contact:
            ld a, (RAM_PLAYER_INVULN)
            or a
            ret nz

            ld a, (RAM_PLAYER_X)
            ld b, a
            ld a, (RAM_ENEMY_X)
            sub b
            add a, 8
            cp 16
            ret nc

            ld a, (RAM_PLAYER_Y)
            ld b, a
            ld a, (RAM_ENEMY_Y)
            sub b
            add a, 8
            cp 16
            ret nc

            call player_take_damage
            ret

enemy_apply_gravity:
            ld a, (RAM_ENEMY_X)
            add a, 1
            ld e, a
            ld a, (RAM_ENEMY_Y)
            add a, 8
            call collision_map_test
            or a
            jr nz, enemy_ground_hit

            ld a, (RAM_ENEMY_X)
            add a, 6
            ld e, a
            ld a, (RAM_ENEMY_Y)
            add a, 8
            call collision_map_test
            or a
            jr nz, enemy_ground_hit

            ld a, (RAM_ENEMY_Y)
            inc a
            ld (RAM_ENEMY_Y), a
            or a
            ret

enemy_ground_hit:
            ld a, (RAM_ENEMY_Y)
            add a, 8
            and $F8
            sub 8
            ld (RAM_ENEMY_Y), a
            scf
            ret

enemy_patrol:
            ld a, (RAM_FRAME_COUNTER)
            ld b, a
            ld a, (RAM_STAGE_ID)
            or a
            ld a, b
            jr z, enemy_patrol_stage1
            and $01
            ret nz
            jr enemy_patrol_step

enemy_patrol_stage1:
            and $03
            ret nz

enemy_patrol_step:

            ld a, (RAM_ENEMY_DIR)
            or a
            jr z, enemy_move_left

            call enemy_can_move_right
            jr c, enemy_flip_left
            ld a, (RAM_ENEMY_X)
            inc a
            ld (RAM_ENEMY_X), a
            ret

enemy_flip_left:
            xor a
            ld (RAM_ENEMY_DIR), a
            ret

enemy_move_left:
            call enemy_can_move_left
            jr c, enemy_flip_right
            ld a, (RAM_ENEMY_X)
            dec a
            ld (RAM_ENEMY_X), a
            ret

enemy_flip_right:
            ld a, 1
            ld (RAM_ENEMY_DIR), a
            ret

enemy_can_move_left:
            ld a, (RAM_ENEMY_X)
            or a
            jr z, enemy_move_blocked
            sub 1
            ld e, a
            ld a, (RAM_ENEMY_Y)
            add a, 7
            call collision_map_test
            or a
            jr nz, enemy_move_blocked
            ld a, (RAM_ENEMY_X)
            sub 1
            ld e, a
            ld a, (RAM_ENEMY_Y)
            add a, 8
            call collision_map_test
            or a
            jr z, enemy_move_blocked
            or a
            ret

enemy_can_move_right:
            ld a, (RAM_ENEMY_X)
            cp SCREEN_PIXELS_X - 8
            jr z, enemy_move_blocked
            add a, 8
            ld e, a
            ld a, (RAM_ENEMY_Y)
            add a, 7
            call collision_map_test
            or a
            jr nz, enemy_move_blocked
            ld a, (RAM_ENEMY_X)
            add a, 8
            ld e, a
            ld a, (RAM_ENEMY_Y)
            add a, 8
            call collision_map_test
            or a
            jr z, enemy_move_blocked
            or a
            ret

enemy_move_blocked:
            scf
            ret

enemy_take_hit:
            ld a, ENEMY_HURT_TICKS
            ld (RAM_ENEMY_HURT_TIMER), a
            ld a, (RAM_PLAYER_FACING)
            or a
            jr z, enemy_knock_left
            ld a, (RAM_ENEMY_X)
            add a, ENEMY_KNOCKBACK_X
            cp SCREEN_PIXELS_X - 8
            jr c, enemy_store_knockback
            ld a, SCREEN_PIXELS_X - 8
            jr enemy_store_knockback

enemy_knock_left:
            ld a, (RAM_ENEMY_X)
            sub ENEMY_KNOCKBACK_X
            jr nc, enemy_store_knockback
            xor a

enemy_store_knockback:
            ld (RAM_ENEMY_X), a
            ld a, (RAM_ENEMY_HP)
            dec a
            ld (RAM_ENEMY_HP), a
            ret nz
            xor a
            ld (RAM_ENEMY_ACTIVE), a
            ld a, ENEMY_RESPAWN_TICKS
            ld (RAM_ENEMY_RESPAWN_TIMER), a
            ret

enemy2_update:
            ld a, (RAM_ENEMY2_ACTIVE)
            or a
            jr nz, enemy2_update_active
            ld a, (RAM_ENEMY2_RESPAWN_TIMER)
            or a
            ret z
            dec a
            ld (RAM_ENEMY2_RESPAWN_TIMER), a
            ret nz
            ld a, 2
            ld (RAM_STAGE_RESET_TIMER), a
            call spawn_enemy_2
            ret

enemy2_update_active:
            ld a, (RAM_ENEMY2_HURT_TIMER)
            or a
            jr z, enemy2_update_reset_gate
            dec a
            ld (RAM_ENEMY2_HURT_TIMER), a

enemy2_update_reset_gate:
            ld a, (RAM_STAGE_RESET_TIMER)
            or a
            jr z, enemy2_update_live
            ret

enemy2_update_live:
            call enemy2_apply_gravity
            jr nc, enemy2_update_contact_only
            call enemy2_patrol

enemy2_update_contact_only:
            call enemy2_check_player_contact

            ld a, (RAM_ENEMY2_HURT_TIMER)
            or a
            ret nz

            ld a, (RAM_ATTACK_ACTIVE)
            or a
            ret z

            ld a, (RAM_ATTACK_X)
            ld b, a
            ld a, (RAM_ENEMY2_X)
            sub b
            add a, 8
            cp 16
            ret nc

            ld a, (RAM_ATTACK_Y)
            ld b, a
            ld a, (RAM_ENEMY2_Y)
            sub b
            add a, 8
            cp 16
            ret nc

            call enemy2_take_hit
            ret

enemy2_check_player_contact:
            ld a, (RAM_PLAYER_INVULN)
            or a
            ret nz

            ld a, (RAM_PLAYER_X)
            ld b, a
            ld a, (RAM_ENEMY2_X)
            sub b
            add a, 8
            cp 16
            ret nc

            ld a, (RAM_PLAYER_Y)
            ld b, a
            ld a, (RAM_ENEMY2_Y)
            sub b
            add a, 8
            cp 16
            ret nc

            call player_take_damage
            ret

enemy2_apply_gravity:
            ld a, (RAM_ENEMY2_X)
            add a, 1
            ld e, a
            ld a, (RAM_ENEMY2_Y)
            add a, 8
            call collision_map_test
            or a
            jr nz, enemy2_ground_hit

            ld a, (RAM_ENEMY2_X)
            add a, 6
            ld e, a
            ld a, (RAM_ENEMY2_Y)
            add a, 8
            call collision_map_test
            or a
            jr nz, enemy2_ground_hit

            ld a, (RAM_ENEMY2_Y)
            inc a
            ld (RAM_ENEMY2_Y), a
            or a
            ret

enemy2_ground_hit:
            ld a, (RAM_ENEMY2_Y)
            add a, 8
            and $F8
            sub 8
            ld (RAM_ENEMY2_Y), a
            scf
            ret

enemy2_patrol:
            ld a, (RAM_FRAME_COUNTER)
            ld b, a
            ld a, (RAM_STAGE_ID)
            or a
            ld a, b
            jr z, enemy2_patrol_stage1
            and $01
            ret nz
            jr enemy2_patrol_step

enemy2_patrol_stage1:
            and $03
            ret nz

enemy2_patrol_step:

            ld a, (RAM_ENEMY2_DIR)
            or a
            jr z, enemy2_move_left

            call enemy2_can_move_right
            jr c, enemy2_flip_left
            ld a, (RAM_ENEMY2_X)
            inc a
            ld (RAM_ENEMY2_X), a
            ret

enemy2_flip_left:
            xor a
            ld (RAM_ENEMY2_DIR), a
            ret

enemy2_move_left:
            call enemy2_can_move_left
            jr c, enemy2_flip_right
            ld a, (RAM_ENEMY2_X)
            dec a
            ld (RAM_ENEMY2_X), a
            ret

enemy2_flip_right:
            ld a, 1
            ld (RAM_ENEMY2_DIR), a
            ret

enemy2_can_move_left:
            ld a, (RAM_ENEMY2_X)
            or a
            jr z, enemy2_move_blocked
            sub 1
            ld e, a
            ld a, (RAM_ENEMY2_Y)
            add a, 7
            call collision_map_test
            or a
            jr nz, enemy2_move_blocked
            ld a, (RAM_ENEMY2_X)
            sub 1
            ld e, a
            ld a, (RAM_ENEMY2_Y)
            add a, 8
            call collision_map_test
            or a
            jr z, enemy2_move_blocked
            or a
            ret

enemy2_can_move_right:
            ld a, (RAM_ENEMY2_X)
            cp SCREEN_PIXELS_X - 8
            jr z, enemy2_move_blocked
            add a, 8
            ld e, a
            ld a, (RAM_ENEMY2_Y)
            add a, 7
            call collision_map_test
            or a
            jr nz, enemy2_move_blocked
            ld a, (RAM_ENEMY2_X)
            add a, 8
            ld e, a
            ld a, (RAM_ENEMY2_Y)
            add a, 8
            call collision_map_test
            or a
            jr z, enemy2_move_blocked
            or a
            ret

enemy2_move_blocked:
            scf
            ret

enemy2_take_hit:
            ld a, ENEMY_HURT_TICKS
            ld (RAM_ENEMY2_HURT_TIMER), a
            ld a, (RAM_PLAYER_FACING)
            or a
            jr z, enemy2_knock_left
            ld a, (RAM_ENEMY2_X)
            add a, ENEMY_KNOCKBACK_X
            cp SCREEN_PIXELS_X - 8
            jr c, enemy2_store_knockback
            ld a, SCREEN_PIXELS_X - 8
            jr enemy2_store_knockback

enemy2_knock_left:
            ld a, (RAM_ENEMY2_X)
            sub ENEMY_KNOCKBACK_X
            jr nc, enemy2_store_knockback
            xor a

enemy2_store_knockback:
            ld (RAM_ENEMY2_X), a
            ld a, (RAM_ENEMY2_HP)
            dec a
            ld (RAM_ENEMY2_HP), a
            ret nz
            xor a
            ld (RAM_ENEMY2_ACTIVE), a
            ld a, ENEMY_RESPAWN_TICKS
            ld (RAM_ENEMY2_RESPAWN_TIMER), a
            ret

player_update_invulnerability:
            ld a, (RAM_PLAYER_INVULN)
            or a
            ret z
            dec a
            ld (RAM_PLAYER_INVULN), a
            ret

player_take_damage:
            ld a, ACTION_TICKS_HURT
            ld (RAM_PLAYER_INVULN), a
            ld (RAM_PLAYER_TIMER), a
            ld a, (RAM_PLAYER_HP)
            or a
            jr z, player_death_respawn
            dec a
            ld (RAM_PLAYER_HP), a
            jr z, player_death_respawn

player_damage_knockback:
            ld a, PLAYER_KNOCKBACK_VY
            ld (RAM_PLAYER_VY), a
            ld a, (RAM_PLAYER_FLAGS)
            and $FE
            ld (RAM_PLAYER_FLAGS), a
            ld a, PLAYER_ACTION_DOWN
            ld (RAM_PLAYER_ACTION), a
            ld a, (RAM_PLAYER_FACING)
            or a
            jr z, player_knock_right
            ld a, (RAM_PLAYER_X)
            sub 8
            ld (RAM_PLAYER_X), a
            ret

player_knock_right:
            ld a, (RAM_PLAYER_X)
            add a, 8
            ld (RAM_PLAYER_X), a
            ret

player_death_respawn:
            call player_respawn
            ld a, PLAYER_START_HP
            ld (RAM_PLAYER_HP), a
            xor a
            ld (RAM_PLAYER_INVULN), a
            ret

player_start_attack:
            ld a, 1
            ld (RAM_ATTACK_ACTIVE), a
            ld a, ACTION_TICKS_ATTACK
            ld (RAM_ATTACK_TIMER), a
            call player_sync_attack
            ret

player_sync_attack:
            ld a, (RAM_PLAYER_Y)
            add a, 1
            ld (RAM_ATTACK_Y), a
            ld a, (RAM_PLAYER_FACING)
            or a
            ld a, (RAM_PLAYER_X)
            jr z, player_attack_left
            add a, 8
            jr player_store_attack_x

player_attack_left:
            sub 8

player_store_attack_x:
            ld (RAM_ATTACK_X), a
            ret

player_check_ground_collision:
            ld a, (RAM_PLAYER_X)
            add a, 1
            ld e, a
            ld a, (RAM_PLAYER_Y)
            add a, 8
            call collision_map_test
            or a
            jr nz, player_ground_hit

            ld a, (RAM_PLAYER_X)
            add a, 6
            ld e, a
            ld a, (RAM_PLAYER_Y)
            add a, 8
            call collision_map_test
            or a
            ret z

player_ground_hit:
            ld a, (RAM_PLAYER_Y)
            add a, 8
            and $F8
            sub 8
            ld (RAM_PLAYER_Y), a
            scf
            ret

player_check_ceiling_collision:
            ld a, (RAM_PLAYER_X)
            add a, 1
            ld e, a
            ld a, (RAM_PLAYER_Y)
            sub 1
            call collision_map_test
            or a
            jr nz, player_ceiling_hit

            ld a, (RAM_PLAYER_X)
            add a, 6
            ld e, a
            ld a, (RAM_PLAYER_Y)
            sub 1
            call collision_map_test
            or a
            jr nz, player_ceiling_hit
            or a
            ret

player_ceiling_hit:
            ld a, (RAM_PLAYER_Y)
            and $F8
            add a, 8
            ld (RAM_PLAYER_Y), a
            scf
            ret

player_check_left_collision:
            ld a, (RAM_PLAYER_X)
            sub 1
            ld e, a
            ld a, (RAM_PLAYER_Y)
            add a, 2
            call collision_map_test
            or a
            jr nz, player_collision_hit
            ld a, (RAM_PLAYER_Y)
            add a, 7
            call collision_map_test
            or a
            jr nz, player_collision_hit
            or a
            ret

player_check_right_collision:
            ld a, (RAM_PLAYER_X)
            add a, 8
            ld e, a
            ld a, (RAM_PLAYER_Y)
            add a, 2
            call collision_map_test
            or a
            jr nz, player_collision_hit
            ld a, (RAM_PLAYER_Y)
            add a, 7
            call collision_map_test
            or a
            jr nz, player_collision_hit
            or a
            ret

player_collision_hit:
            scf
            ret

collision_map_test:
            srl a
            srl a
            srl a
            ld l, a
            ld h, 0
            add hl, hl
            add hl, hl
            add hl, hl
            add hl, hl
            add hl, hl
            ld a, e
            srl a
            srl a
            srl a
            ld e, a
            ld d, 0
            add hl, de
            ld de, (RAM_STAGE_COLL_PTR)
            add hl, de
            ld a, (hl)
            ret

player_respawn:
            ld a, (RAM_STAGE_SPAWN_X)
            ld (RAM_PLAYER_X), a
            ld a, (RAM_STAGE_SPAWN_Y)
            ld (RAM_PLAYER_Y), a
            xor a
            ld (RAM_ATTACK_ACTIVE), a
            ld (RAM_ATTACK_TIMER), a
            ld (RAM_PLAYER_VY), a
            ld (RAM_PLAYER_TIMER), a
            ld (RAM_PLAYER_ACTION), a
            ld (RAM_PLAYER_FACING), a
            ld (RAM_PLAYER_INVULN), a
            ld a, PLAYER_FLAG_GROUNDED
            ld (RAM_PLAYER_FLAGS), a
            ret
