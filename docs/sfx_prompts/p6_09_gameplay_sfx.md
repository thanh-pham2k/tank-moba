# Tank Chaos — Pack 09 · Prompt âm thanh gameplay

## Kết quả kiểm kê

Nền và Props đã có texture trong Arena. HUD, thanh khiên và tám loại Energy đã có hình riêng. Bộ vật liệu xe và ba flipbook 3×3 đã nằm trong repo để gắn vào prefab và thử trực tiếp. Repo còn có ảnh VFX rời cho nổ, tia lửa, chớp đầu nòng và khói. Chỉ nên đặt thêm ảnh cho các điểm thiếu được phát hiện sau khi thử số asset này trong game.

Âm thanh là nhóm còn thiếu asset nguồn. [CombatFeedback.gd](../../scripts/combat/CombatFeedback.gd) đang tổng hợp bốn cue FIRE, HIT, BREAK và PICKUP bằng sóng và noise. Tường vỡ và xe bị hạ dùng chung BREAK. Va chạm đạn dùng chung HIT. Đây là nơi Pack 09 tạo khác biệt rõ khi chơi, nhất là khi xe tự bắn nhanh và nhiều đạn trúng cùng lúc.

## Bối cảnh cho agent tạo âm thanh

Tank Chaos là game xe tăng PvE low-poly kiểu đồ chơi. Một số lượt bắn diễn ra tự động, vì vậy chớp âm phải gọn và nghe lặp được. Tường gạch vỡ, thùng gỗ vỡ và xe bị hạ cần có tiếng khác nhau để người chơi nhận biết sự kiện ngoài vùng nhìn. Cue khiên và cue nhặt Energy cần dễ phân biệt với tiếng va chạm đạn.

Mỗi khối tiếng Anh là một prompt độc lập cho **một file audio**. Chạy riêng từng khối. Atlas 3×3 dùng cho ảnh, còn âm thanh cần file riêng để Godot trigger đúng sự kiện và phát âm thanh đúng vị trí.

### Bàn giao

- Lưu file gốc vào `inbox/p6_09_sfx/` theo đúng tên từng prompt. Định dạng ưu tiên WAV PCM mono, 48 kHz, 16 hoặc 24 bit. Nếu công cụ chỉ xuất định dạng khác, bàn giao file gốc và ghi định dạng để chuyển khi adapt.
- Mỗi file chứa đúng một sự kiện, không có giọng nói, nhạc, tiếng nền hoặc đoạn lặp. Cắt im lặng đầu clip, giữ phần tắt tự nhiên và chừa headroom. Thời lượng trong tiêu đề là mục tiêu gần đúng.
- Tạo **01–05 trước**. Nghe thử bắn liên thanh và nhiều impact gần nhau, rồi cân âm lượng trong Godot. 06–09 bổ sung tín hiệu riêng khi tích hợp.

## 01 — Chớp âm đầu nòng · 90–140 ms

```text
Generate one isolated mono sound effect for a small toy-like arcade tank
firing a single shell. Start with a tight mechanical click and a sharp,
dry low-mid pop. Let the body decay almost immediately with a short
warm tail. Target 90–140 milliseconds. It must stay comfortable when
repeated rapidly. Keep the transient distinct with controlled bass.
No room echo, realistic battlefield recording, background noise,
music, voice, or second shot. Export one file named sfx_tank_fire.wav.
```

## 02 — Đạn trúng giáp xe · 90–150 ms

```text
Generate one isolated mono sound effect of a small arcade tank shell
striking armored metal. Start with a short metallic tick, add a compact
midrange clang and a tiny falling ring. Target 90–150 milliseconds.
It should read as confirmed damage and stay crisp among repeated
hits. Avoid a long bell-like resonance, ricochet whistle, bass boom,
music, voice, or ambience. Export one file named sfx_hit_armor.wav.
```

## 03 — Đạn trúng đá hoặc tường · 100–180 ms

```text
Generate one isolated mono sound effect of a toy-like tank shell
hitting solid stone. Start with a blunt dry crack and finish with a
tiny granular grit tail. Target 100–180 milliseconds. Use a softer,
less metallic attack and no ringing tone so it is distinguishable
from armor damage. No large collapse, extended debris, music,
voice, or ambience. Export one file named sfx_hit_stone.wav.
```

## 04 — Xe bị hạ · 350–550 ms

```text
Generate one isolated mono destruction sound for a toy-like low-poly
arcade tank. Use one rounded low-mid burst followed by a few short
metal-piece rattles and a quick decay. Target 350–550 milliseconds.
Make it fuller and more decisive than a wall collapse. Keep low bass
controlled so it can play alongside other battle sounds. No realistic
large-scale explosion recording, long reverb, music, voice, or ambience.
Export one file named sfx_tank_destroyed.wav.
```

## 05 — Nhặt Energy · 180–280 ms

```text
Generate one isolated mono arcade pickup sound for collecting Energy
in a toy-like tank game. Use two very short rising pitched notes with
a bright rounded attack and a quick clean decay. Target 180–280
milliseconds. Make it positive, light and distinct from a metal hit or
shield impact. No voice, music bed, glittering reverb, or ambient noise.
Export one file named sfx_energy_pickup.wav.
```

## 06 — Tường gạch sập · 220–350 ms

```text
Generate one isolated mono sound for a small destructible brick wall
segment collapsing in a low-poly arcade tank game. Start with one dry
crack, followed by a few chunky terracotta rubble taps and a soft dusty
tail. Target 220–350 milliseconds. Keep the sound midrange, compact, and
less bass-heavy than tank destruction. No metallic clang, giant
building collapse, voice, music, or ambience.
Export one file named sfx_brick_break.wav.
```

## 07 — Thùng gỗ vỡ · 180–280 ms

```text
Generate one isolated mono sound for a wooden supply crate breaking
in a toy-like arcade tank game. Use a tight hollow wooden crack and
two very short splinter taps. Target 180–280 milliseconds. Make it
lighter and more hollow than falling bricks. Avoid glass shattering,
metal, coins, a long debris tail, music, voice, or ambience.
Export one file named sfx_crate_break.wav.
```

## 08 — Khiên chặn đạn · 120–200 ms

```text
Generate one isolated mono sound for a shell contacting an active
energy shield and dealing no damage. Start with a soft bright tap,
followed by a short descending blue-energy shimmer. Target 120–200
milliseconds. Make it lighter than an armor hit, with no metallic
clang or rising reward sound. It must remain comfortable if triggered
repeatedly. No shield activation loop, voice, music, or ambience.
Export one file named sfx_shield_impact.wav.
```

## 09 — Cảnh báo NPC sắp bắn · 100–160 ms

```text
Generate one isolated mono warning cue for a toy-like arcade tank game.
It plays once when an NPC displays an exclamation mark before firing.
Use one short dry mid-high electronic tick with a firm onset and quick
cutoff. Target 100–160 milliseconds. It should be audible over firing
but quieter than a main shot. Avoid sirens, repeated beeps, a rising
reward chime, realistic alarms, voice, music, or ambience.
Export one file named sfx_enemy_aim_warning.wav.
```

## Móc tích hợp trong Godot

| File | Sự kiện và vị trí phát |
| --- | --- |
| `sfx_tank_fire.wav` | Một lần mỗi lượt bắn tại đầu nòng. Triple và Five-Way vẫn phát một cue cho cả volley. |
| `sfx_hit_armor.wav` | Đạn trúng xe và xuyên hoặc gây sát thương qua lớp giáp. |
| `sfx_hit_stone.wav` | Đạn va đá, tường hoặc vật cản cứng tại điểm va chạm. |
| `sfx_tank_destroyed.wav` | Một lần tại vị trí xe bị hạ. |
| `sfx_energy_pickup.wav` | Một lần lúc nhận Energy, theo luồng collect hiện có. |
| `sfx_brick_break.wav` | Tường phá được bị phá hủy. |
| `sfx_crate_break.wav` | Thùng tiếp tế bị phá hủy. |
| `sfx_shield_impact.wav` | Khiên đang bật và thực sự chặn đạn. |
| `sfx_enemy_aim_warning.wav` | Một lần mỗi lần vào trạng thái cảnh báo có dấu chấm than. |

Khi adapt, chuẩn hóa tên và định dạng vào `assets/audio/sfx/`. Giữ âm tổng hợp hiện tại làm fallback trong lúc chuyển từng cue. Khi test, ưu tiên so sánh âm khiên với trúng giáp, vỡ gạch với vỡ thùng, và độ rõ của âm nhặt Energy khi nhiều xe bắn liên tục.
