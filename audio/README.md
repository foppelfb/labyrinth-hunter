# Sounds

Drop a file here named as below, as `.ogg`, `.wav` or `.mp3`, and the game uses it
on the next start. A missing file is simply silent.

All sounds are from [freesound.org](https://freesound.org), licensed CC0.

| Name | When it plays |
|---|---|
| `ambience` | All the time, restarted when it ends |
| `player_step` | Looped while you walk |
| `player_run` | Looped while you run |
| `giant_step` * | Every 2.8 m the Giant walks |
| `giant_alert` * | He catches sight of you |
| `giant_attack` * | He catches you |
| `caught` | You die |
| `escaped` | You get out |
| `door_open` | A magic door opens |
| `door_pass` | You walk through one |
| `beacon` | A beacon lights |
| `paint` | Looped while you paint |
| `denied` | No door or beacon could be used |

`*` comes from the Giant's position, so you can hear where he is: use mono files.

## Rebuilding

The `.ogg` files here are built from the recordings in `originals/`, which are not
in git. After replacing a recording, adjust its cut in `tools/build_audio.sh` and run
`sh tools/build_audio.sh`.
