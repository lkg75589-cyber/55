extends Node

var _effects_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer
var _sample_rate := 22050


func _ready() -> void:
    _effects_player = AudioStreamPlayer.new()
    _effects_player.volume_db = -4.0
    add_child(_effects_player)

    _ambience_player = AudioStreamPlayer.new()
    _ambience_player.volume_db = -19.0
    add_child(_ambience_player)
    _ambience_player.stream = _make_ambience()
    _ambience_player.play()


func play_scan() -> void:
    _play_tone(580.0, 0.42, 0.18, true)


func play_relay() -> void:
    _play_chord([392.0, 523.25, 659.25], 0.72)


func play_footstep() -> void:
    _play_tone(78.0, 0.09, 0.16, false)


func play_locked() -> void:
    _play_chord([165.0, 123.0], 0.2)


func _play_tone(frequency: float, duration: float, volume: float, sweep: bool) -> void:
    var count := int(_sample_rate * duration)
    var data := PackedByteArray()
    data.resize(count * 2)
    for i in range(count):
        var t := float(i) / _sample_rate
        var progress := float(i) / maxf(float(count), 1.0)
        var current_frequency := lerpf(frequency * 1.8, frequency * 0.58, progress) if sweep else frequency
        var envelope := pow(1.0 - progress, 2.0)
        var wave := sin(TAU * current_frequency * t) * 0.7
        wave += sin(TAU * current_frequency * 2.01 * t) * 0.18
        wave += sin(TAU * current_frequency * 0.5 * t) * 0.12
        data.encode_s16(i * 2, int(clampf(wave * envelope * volume, -1.0, 1.0) * 32767.0))
    _play_pcm(data, false, count)


func _play_chord(frequencies: Array, duration: float) -> void:
    var count := int(_sample_rate * duration)
    var data := PackedByteArray()
    data.resize(count * 2)
    for i in range(count):
        var t := float(i) / _sample_rate
        var progress := float(i) / maxf(float(count), 1.0)
        var envelope := pow(1.0 - progress, 1.5)
        var wave := 0.0
        for frequency in frequencies:
            wave += sin(TAU * float(frequency) * t)
        wave /= maxf(float(frequencies.size()), 1.0)
        wave += sin(TAU * 42.0 * t) * 0.06
        data.encode_s16(i * 2, int(clampf(wave * envelope * 0.42, -1.0, 1.0) * 32767.0))
    _play_pcm(data, false, count)


func _make_ambience() -> AudioStreamWAV:
    var duration := 5.0
    var count := int(_sample_rate * duration)
    var data := PackedByteArray()
    data.resize(count * 2)
    for i in range(count):
        var t := float(i) / _sample_rate
        var wave := sin(TAU * 54.0 * t) * 0.28
        wave += sin(TAU * 81.0 * t) * 0.19
        wave += sin(TAU * 109.0 * t) * 0.08
        wave += sin(TAU * 0.2 * t) * 0.08 * sin(TAU * 37.0 * t)
        data.encode_s16(i * 2, int(wave * 2500.0))
    var wav := AudioStreamWAV.new()
    wav.format = AudioStreamWAV.FORMAT_16_BITS
    wav.mix_rate = _sample_rate
    wav.stereo = false
    wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
    wav.loop_begin = 0
    wav.loop_end = count
    wav.data = data
    return wav


func _play_pcm(data: PackedByteArray, looping: bool, sample_count: int) -> void:
    var wav := AudioStreamWAV.new()
    wav.format = AudioStreamWAV.FORMAT_16_BITS
    wav.mix_rate = _sample_rate
    wav.stereo = false
    wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if looping else AudioStreamWAV.LOOP_DISABLED
    wav.loop_begin = 0
    wav.loop_end = sample_count if looping else 0
    wav.data = data
    _effects_player.stream = wav
    _effects_player.play()
