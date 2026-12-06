; not zero if an NPC movement script is running, the player character is
; automatically stepping down from a door, or joypad states are being simulated
IsPlayerCharacterBeingControlledByGame::
	ld a, [wNPCMovementScriptPointerTableNum]
	and a
	ret nz
	ld a, [wd736]
	bit 1, a ; currently stepping down from door bit
	ret nz
	ld a, [wd730]
	and $80
	ret

RunNPCMovementScript::
	ld hl, wd736
	bit 0, [hl]
	res 0, [hl]
	jr nz, .playerStepOutFromDoor
	ld a, [wNPCMovementScriptPointerTableNum]
	and a
	ret z
	dec a
	add a
	ld d, 0
	ld e, a
	ld hl, .NPCMovementScriptPointerTables
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ldh a, [hLoadedROMBank]
	push af
	ld a, [wNPCMovementScriptBank]
	ldh [hLoadedROMBank], a
	ld [MBC1RomBank], a
	ld a, [wNPCMovementScriptFunctionNum]
	call CallFunctionInTable
	pop af
	ldh [hLoadedROMBank], a
	ld [MBC1RomBank], a
	ret

.NPCMovementScriptPointerTables
	dw PalletMovementScriptPointerTable
	dw PewterMuseumGuyMovementScriptPointerTable
	dw PewterGymGuyMovementScriptPointerTable
.playerStepOutFromDoor
	farjp PlayerStepOutFromDoor

EndNPCMovementScript::
	farjp _EndNPCMovementScript

DebugPressedOrHeldB:: ; dummy except in _DEBUG
; This is used to skip Trainer battles, the
; Safari Game step counter, and some NPC scripts.
IF DEF(_DEBUG)
	ld a, [wd732]
	bit BIT_DEBUG_MODE, a
	ret z
	ldh a, [hJoyHeld]
	bit BIT_B_BUTTON, a
	ret nz
	ldh a, [hJoyPressed]
	bit BIT_B_BUTTON, a
ENDC
	ret

; Called by UpdateNPCSprite with its ROM bank loaded.
; Set carry if the scripted movement command was handled.
FastNPCMovement::
	cp NPC_MOVEMENT_DOWN_FAST
	jr z, .fastDown
	cp NPC_MOVEMENT_UP_FAST
	jr z, .fastUp
	cp NPC_MOVEMENT_LEFT_FAST
	jr z, .fastLeft
	cp NPC_MOVEMENT_RIGHT_FAST
	jr z, .fastRight
	and a
	ret
.fastDown
	lb de, 1, 0
	ld c, SPRITE_FACING_DOWN
	jr .fastMove
.fastUp
	lb de, -1, 0
	ld c, SPRITE_FACING_UP
	jr .fastMove
.fastLeft
	lb de, 0, -1
	ld c, SPRITE_FACING_LEFT
	jr .fastMove
.fastRight
	lb de, 0, 1
	ld c, SPRITE_FACING_RIGHT
.fastMove
	ld h, HIGH(wSpriteStateData1)
	ldh a, [hCurrentSpriteOffset]
	add SPRITESTATEDATA1_FACINGDIRECTION
	ld l, a
	ld [hl], c
	ldh a, [hCurrentSpriteOffset]
	add SPRITESTATEDATA1_YSTEPVECTOR
	ld l, a
	ld [hl], d
	inc l
	inc l
	ld [hl], e
	ld h, HIGH(wSpriteStateData2)
	ldh a, [hCurrentSpriteOffset]
	add SPRITESTATEDATA2_MAPY
	ld l, a
	ld a, [hl]
	add d
	ld [hli], a
	ld a, [hl]
	add e
	ld [hl], a
	ldh a, [hCurrentSpriteOffset]
	ld l, a
	ld [hl], 8
	dec h
	inc l
	ld [hl], MOVEMENTSTATUS_POS
	call UpdateSpriteImage
	scf
	ret

; Advance an extra pixel before the normal walking animation update.
UpdateSpriteScreenPosition::
	ld h, HIGH(wSpriteStateData1)
	ldh a, [hCurrentSpriteOffset]
	add SPRITESTATEDATA1_YSTEPVECTOR
	ld l, a
	ld a, [hli]
	add [hl]
	ld [hli], a
	ld a, [hli]
	add [hl]
	ld [hl], a
	jp UpdateSpriteInWalkingAnimation
