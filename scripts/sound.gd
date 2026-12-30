class_name Sound
extends Node
## All sounds are made by code, so there are no audio files to license.
const RATE := 22050
var muted := false
var _engine := AudioStreamPlayer.new()
var _players: Array[AudioStreamPlayer] = []
var _clips := {}

func _ready() -> void:
	var loop := PackedFloat32Array(); loop.resize(441)  # 50 Hz engine note, soft saw wave
	for i in loop.size():
		var v := 0.0
		for h in range(1, 9): v += sin(TAU * h * i / loop.size()) / h / (1 + h * 0.18)
		loop[i] = v * 0.4
	var e := _wav(loop); e.loop_mode = AudioStreamWAV.LOOP_FORWARD; e.loop_end = loop.size()
	_engine.stream = e; _engine.volume_db = -80; add_child(_engine); _engine.play()
	for i in 4:
		var p := AudioStreamPlayer.new(); add_child(p); _players.append(p)
	_clips.flip = _tune([880, 1175], 0.09)
	_clips.big = _tune([880, 1175, 1397, 1760], 0.09)
	_clips.win = _tune([523, 659, 784, 1047], 0.11)
	var crash := PackedFloat32Array(); crash.resize(RATE / 2)
	for i in crash.size():
		var k := 1.0 - float(i) / crash.size()
		crash[i] = (randf() * 2 - 1) * k * k * k * 0.5 + sin(TAU * 70 * i / RATE) * k * k * 0.35
	_clips.crash = _wav(crash)
	var wet := PackedFloat32Array(); wet.resize(RATE * 6 / 10); var soft := 0.0
	for i in wet.size(): var k := 1.0 - float(i) / wet.size(); soft = lerpf(soft, randf() * 2 - 1, 0.08 + 0.35 * k); wet[i] = soft * k * k * minf(1, i / 500.0) * 0.9
	_clips.splash = _wav(wet)
	var jet := PackedFloat32Array(); jet.resize(RATE); var rush := 0.0
	for i in jet.size(): var k := float(i) / jet.size(); rush = lerpf(rush, randf() * 2 - 1, 0.1 + 0.4 * (1 - k)); jet[i] = (rush + sin(TAU * (90 + 160 * k) * i / RATE) * 0.3) * minf(1, k * 12) * (1 - k) * 0.8
	_clips.whoosh = _wav(jet)
	_clips.thud = _hit([52, 78, 131], 0.24, 0.3, 0.0); _clips.clank = _hit([310, 743, 1187], 0.28, 0.16, 0.0); _clips.click = _hit([1400, 2100], 0.05, 0.2, 0.0); _clips.boing = _hit([190], 0.35, 0.3, 14.0)

func _hit(notes: Array, length: float, loud: float, wobble: float) -> AudioStreamWAV:  # metal knock, or a wobbly spring
	var d := PackedFloat32Array(); d.resize(int(length * RATE))
	for i in d.size():
		var t := float(i) / RATE; var k := 1 - t / length; var v := 0.0
		for f in notes: v += sin(TAU * f * t + sin(TAU * wobble * t) * (3.0 if wobble else 0.0))
		d[i] = v * loud * k * k * k
	return _wav(d)

func _tune(notes: Array, each: float) -> AudioStreamWAV:
	var n := int(each * RATE); var d := PackedFloat32Array(); d.resize(n * notes.size() + n)
	for j in notes.size():
		for i in n * 2:
			if j * n + i < d.size(): d[j * n + i] += signf(sin(TAU * notes[j] * i / RATE)) * 0.1 * pow(1 - i / (n * 2.0), 2)
	return _wav(d)

func _wav(d: PackedFloat32Array) -> AudioStreamWAV:
	var b := PackedByteArray(); b.resize(d.size() * 2)
	for i in d.size(): b.encode_s16(i * 2, int(clampf(d[i], -1, 1) * 32000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = RATE; w.data = b
	return w

func play(clip: String) -> void:
	if muted: return
	for p in _players:
		if not p.playing: p.stream = _clips[clip]; p.play(); return

func engine(on: bool, speed: float, pedal: bool, delta: float) -> void:
	var target := (-15.0 if pedal else -22.0) if on and not muted else -80.0
	_engine.volume_db = move_toward(_engine.volume_db, target, delta * 400)
	_engine.pitch_scale = lerpf(_engine.pitch_scale, 0.72 + minf(1, speed / 650) * 1.35 + (0.25 if pedal else 0.0), minf(1, delta * 6))
