' REQ: AUDIO
' DIALECT: any
' COVERS: PLAY PLAY-TONE PLAY-STOP PLAY-VOLUME MM.INFO(-SOUND
' Nothing is listened to: only the state MM.INFO(SOUND) reports. A short, quiet tone is played.
Option Explicit
ct_begin "audio"
ct_eq_s "nothing is playing", MM.Info(SOUND), "OFF"
Play Volume 10, 10
Play Tone 440, 440, 200
ct_eq_s "a tone is playing", MM.Info(SOUND), "TONE"
Pause 400
ct_eq_s "a timed tone stops by itself", MM.Info(SOUND), "OFF"
Play Tone 440, 440
Pause 50
ct_eq_s "an untimed tone goes on", MM.Info(SOUND), "TONE"
Play Stop
ct_eq_s "play stop stops it", MM.Info(SOUND), "OFF"
Play Volume 100, 100
ct_end
End
