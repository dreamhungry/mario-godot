class_name C
extends RefCounted

const SCREEN_WIDTH := 800
const SCREEN_HEIGHT := 600
const GROUND_HEIGHT := 538

const SIZE_MULTIPLIER := 2.5
const BRICK_SIZE_MULTIPLIER := 2.69
const BACKGROUND_MULTIPLIER := 2.679
const TEXT_MULTIPLIER := 2.9

const WALK_ACCEL := 0.15
const RUN_ACCEL := 20.0
const SMALL_TURNAROUND := 0.35
const GRAVITY := 1.01
const JUMP_GRAVITY := 0.31
const JUMP_VEL := -10.0
const MAX_Y_VEL := 11.0
const MAX_RUN_SPEED := 800.0
const MAX_WALK_SPEED := 6.0

# Mario states
const STAND := "standing"
const WALK := "walk"
const JUMP := "jump"
const FALL := "fall"
const SMALL_TO_BIG := "small to big"
const BIG_TO_FIRE := "big to fire"
const BIG_TO_SMALL := "big to small"
const FLAGPOLE := "flag pole"
const WALKING_TO_CASTLE := "walking to castle"
const END_OF_LEVEL_FALL := "end of level fall"
const DEATH_JUMP := "death jump"
const BOTTOM_OF_POLE := "bottom of pole"

const LEFT := "left"
const RIGHT := "right"
const JUMPED_ON := "jumped on"
const SHELL_SLIDE := "shell slide"

const RESTING := "resting"
const BUMPED := "bumped"
const OPENED := "opened"
const REVEAL := "reveal"
const SLIDE := "slide"
const SPIN := "spin"
const BOUNCE := "bounce"
const FLYING := "flying"
const BOUNCING := "bouncing"
const EXPLODING := "exploding"

# Brick / coin box contents
const MUSHROOM := "mushroom"
const STAR := "star"
const FIREFLOWER := "fireflower"
const SIXCOINS := "6coins"
const COIN := "coin"
const LIFE_MUSHROOM := "1up_mushroom"
const FIREBALL := "fireball"

const GOOMBA := "goomba"
const KOOPA := "koopa"

# Level states
const FROZEN := "frozen"
const NOT_FROZEN := "not frozen"
const IN_CASTLE := "in castle"
const FLAG_AND_FIREWORKS := "flag and fireworks"

const TOP_OF_POLE := "top of pole"
const SLIDE_DOWN := "slide down"

const ONEUP := "379"

const PLAYER1 := "1 player"
const PLAYER2 := "2 player"

# OverheadInfo states
const LEVEL := "level"
const FAST_COUNT_DOWN := "fast count down"
const END_OF_LEVEL := "end of level"

# Game states
const MAIN_MENU := "main menu"
const LOAD_SCREEN := "load screen"
const TIME_OUT := "time out"
const GAME_OVER := "game over"
const LEVEL1 := "level1"

# game_info keys
const COIN_TOTAL := "coin total"
const SCORE := "score"
const TOP_SCORE := "top score"
const LIVES := "lives"
const CURRENT_TIME := "current time"
const LEVEL_STATE := "level state"
const CAMERA_START_X := "camera start x"
const MARIO_DEAD := "mario dead"

# Sound states
const NORMAL := "normal"
const STAGE_CLEAR := "stage clear"
const WORLD_CLEAR := "world clear"
const TIME_WARNING := "time warning"
const SPED_UP_NORMAL := "sped up normal"
const MARIO_INVINCIBLE := "mario invincible"

# Drawing order (blit_everything in level1.py)
const LAYER_BACKGROUND := -10
const LAYER_POWERUP := 10
const LAYER_COIN := 11
const LAYER_BRICK := 12
const LAYER_COIN_BOX := 13
const LAYER_DYING := 14
const LAYER_SHELL := 15
const LAYER_BRICK_PIECES := 16
const LAYER_FLAG_POLE := 17
const LAYER_MARIO_ENEMY := 18
const LAYER_SCORE := 19
