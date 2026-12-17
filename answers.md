# Lab L4 · answers.md (TH)

ชื่อ-สกุล: จิรวัฒน์ หอยบาง
รหัสนักศึกษา: 67125740
ลิงก์ repo: https://github.com/jirawathoybang/lab04_navigation

## ตาราง story → หน้าจอ → route

| Story | หน้าจอ (class) | route และข้อมูลบนลูกศร |
|---|---|---|
| S1 See my task list | `HomeScreen` (หน้าแรก, hub) | `MaterialApp(home: HomeScreen())` ใน main.dart |
| S2 Add a task | `AddScreen` | Home → Add: `push(AddScreen())` ไม่มีข้อมูลเข้า · Add → Home: `pop(Task(title))` |
| S3 Open a task, mark it done | `DetailScreen` | Home → Detail: `push(DetailScreen(task: t))` · Detail → Home: `pop(true)` แล้ว Home ตั้ง `t.done = true` |
| S4 Going back never loses my list | ลูกศร back ของ Add และ Detail | back = `pop(null)` Home ไม่แก้ลิสต์ ลิสต์คงเดิม |

Home เป็นศูนย์กลาง ทุกลูกศรเริ่มจาก Home และกลับมาที่ Home

## Q1 · Story สู่โค้ด
HomeScreen ตอบ S1 เพราะเป็นหน้าแรกที่แสดงลิสต์ task ส่วน AddScreen กับลูกศรไป-กลับระหว่าง Home กับ Add ตอบ S2 ส่วน DetailScreen กับลูกศร push(task) และ pop(true) ตอบ S3 สำหรับ S4 คือลูกศร back ที่ส่ง null กลับมา โดย Home ไม่แตะลิสต์

ลูกศรที่เลือก: **S2 Add → Home: pop(Task(title))**
- ฝั่งส่ง: ใน `add_screen.dart` ภายใน `onSubmitted` บรรทัด `Navigator.pop(context, Task(t));` ปิดหน้า Add และส่ง Task ใหม่กลับไป
- ฝั่งรับ: ใน `home_screen.dart` ฟังก์ชัน `_openAdd()` บรรทัด `final task = await Navigator.push(context, MaterialPageRoute<Task>(builder: (_) => const AddScreen()));` รอจนหน้า Add pop แล้วรับค่าที่ส่งกลับมาเป็น `task` จากนั้น `setState(() => _tasks.add(task));` เพิ่มแถวใหม่

## Q2 · การไหลของข้อมูล
Detail รับ Task ทาง constructor (`DetailScreen(task: t)`) เพราะเป็นวิธีส่งข้อมูลเข้าหน้าจอที่ชัดเจนที่สุด ใครเปิด Detail ก็ต้องส่ง Task มาด้วย และ Detail อ่านผ่าน `widget.task` ได้เลยโดยไม่ต้องรู้จักลิสต์ของ Home ส่วนผลลัพธ์ใช้วิธีให้ Home `await` ค่าจาก `pop` เพราะลิสต์ `_tasks` เป็น state ของ Home มีแค่ Home ที่เรียก `setState` บนลิสต์นี้ได้ ถ้าหน้าอื่นแก้ลิสต์เอง Home จะไม่ rebuild และหน้าจอจะผูกกันแน่นจนแก้ยาก แบบนี้ Add กับ Detail แค่ส่งผลกลับ ส่วน Home เป็นคนตัดสินใจแก้ลิสต์

ถ้าผู้ใช้กด back ค่าที่ได้คือ `null` โค้ดของผมรับมือด้วยการเช็กก่อนแก้ลิสต์ ใน `_openAdd()` ใช้ `if (!mounted || task == null) return;` จึงไม่เพิ่มอะไร ส่วนใน `_openDetail()` ใช้ `if (!mounted || done != true) return;` จึงไม่เปลี่ยนสถานะ task ตอนทดสอบกด back จากหน้า Add ลิสต์ไม่เปลี่ยนและแอปไม่ crash

## Q3 · Lifecycle
log จริงจากการเปิดแถว → กดปุ่ม Home → เปิดแอปกลับ → กด back (ตัดบรรทัด log ของระบบ Android ออก):

```
I/flutter ( 2602): Detail: initState
I/flutter ( 2602): App: paused
I/flutter ( 2602): Detail: dispose
```

ลำดับเป็นแบบนี้เพราะ `initState` ทำงานครั้งเดียวตอน push หน้า Detail แล้วสร้าง State ขึ้นมา พอกดปุ่ม Home แอปถูกพับไปอยู่เบื้องหลัง (ใน log เห็น `visibilityChanged ... newVisibility=false` ก่อน) `AppLifecycleListener` จึงเรียก `onPause` และพิมพ์ `App: paused` แต่หน้า Detail ยังไม่ถูกทำลาย เปิดแอปกลับมาก็ยังอยู่ที่หน้า Detail สุดท้ายตอนกด back หน้า Detail ถูก pop และ State ถูกทิ้ง `dispose` จึงทำงานครั้งเดียวเป็นบรรทัดสุดท้าย

ตอนทดลองครั้งแรก ผมกด back ออกจาก Detail ก่อนแล้วค่อยกดปุ่ม Home จึงไม่มี `App: paused` เพราะ `dispose` เรียก `_app.dispose()` ไปแล้ว ตัวฟัง onPause จึงไม่อยู่แล้ว

แอปจริงควรบันทึกข้อมูลที่ยังไม่ได้เก็บใน `onPause` เช่น ลิสต์ task ล่าสุดและสถานะ Done ข้อความที่พิมพ์ค้างไว้ในหน้า Add ลงที่เก็บถาวร (เช่น shared_preferences) เพราะหลังจากแอปไปอยู่เบื้องหลัง ระบบอาจปิดแอปได้ทุกเมื่อโดยไม่แจ้ง ถ้าไม่บันทึกตอนนี้ข้อมูลจะหาย

## ตารางทดสอบ

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| Normal | + → พิมพ์ “Lab report” → Enter | แถวใหม่ “Lab report” สถานะ Open | กลับมาหน้า Home มีแถวใหม่ “Lab report” สถานะ Open |
| Boundary | + → พิมพ์แต่ช่องว่าง → Enter | อยู่หน้า Add ไม่มีอะไรเพิ่ม | ยังอยู่หน้า Add ไม่มีแถวใหม่ |
| Failure | + → กดลูกศร back โดยไม่พิมพ์ | กลับ Home ลิสต์ไม่เปลี่ยน ไม่ crash | กลับมาหน้า Home ลิสต์ไม่เปลี่ยน แอปไม่ crash |
| Normal | แตะแถว → Mark done | แถวนั้นแสดง Done | แถวนั้นเปลี่ยนเป็น Done |
| Lifecycle | เปิดแถว → ปุ่ม Home → เปิดแอปอีกครั้ง → back | initState → paused → dispose | `Detail: initState` → `App: paused` → `Detail: dispose` (log ใน Q3) |

## การใช้ AI
ใช้ Claude ช่วยอธิบายขั้นตอนตามสไลด์ ช่วยอธิบายว่าทำไมตอนแรก log ไม่มี `App: paused` (กดปุ่มผิดลำดับ) และช่วยร่างคำตอบในไฟล์นี้ ผมพิมพ์โค้ดทั้ง 5 ไฟล์เอง วาดแผนผัง navigation เอง ทดลองทุกกรณีในตารางบน emulator เอง และตรวจว่าคำตอบตรงกับโค้ดและผลที่เห็นจริง