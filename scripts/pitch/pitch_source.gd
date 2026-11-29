@abstract
class_name PitchSource
extends Node
## Platform-independent pitch input. Everything above this class is shared
## across web, Android and XR; only subclasses know where the audio comes from.
##
## Subclasses: WebPitchSource (JS AudioWorklet), FakePitchSource (editor demo).
## Later: a native GDExtension source using AudioEffectCapture.

signal state_changed(state: State, message: String)

enum State { IDLE, STARTING, RUNNING, ERROR }

var state: State = State.IDLE
var error_message := ""     ## why it's in ERROR


@abstract func start() -> void
@abstract func stop() -> void

## Returns every frame produced since the last call, oldest first.
@abstract func poll() -> Array[PitchFrame]

## Current time on the same clock as PitchFrame.time.
@abstract func now() -> float


func describe() -> String:
	return ""


## Available inputs as [{id, label}] (empty until the platform allows listing).
func devices() -> Array:
	return []


func current_device() -> String:
	return ""


## Ask the platform for the input list again (it can change: plugged in,
## permission granted). Cheap; the picker calls it every couple of seconds.
func refresh_devices() -> void:
	pass


## Why the mic couldn't start (permission refused, no device...), or "".
func mic_error() -> String:
	return error_message if state == State.ERROR else ""


## Switch input device ("" = platform default). Restarts if running.
func select_device(_id: String) -> void:
	pass


## True when the input is exact digital silence (wrong device), not a quiet room.
func input_silent() -> bool:
	return false


func _set_state(s: State, message := "") -> void:
	if s == state and message == "":
		return
	state = s
	error_message = message if s == State.ERROR else ""
	state_changed.emit(s, message)
