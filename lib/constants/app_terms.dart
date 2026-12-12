class AppTerms {
  /// The text for the app's language. The Thai text is the original; the
  /// English one is a translation of it.
  static String termsOfServiceFor(String languageCode) =>
      languageCode == 'en' ? termsOfServiceEn : termsOfService;

  static String privacyPolicyFor(String languageCode) =>
      languageCode == 'en' ? privacyPolicyEn : privacyPolicy;

  static const String termsOfService = '''
1. ข้อตกลงทั่วไปและสถานะของผู้ให้บริการ
แอปพลิเคชัน "Give & Take" ("ผู้ให้บริการ") เป็นเพียงแพลตฟอร์มสื่อกลางที่อำนวยความสะดวกในการติดต่อและแลกเปลี่ยนสิ่งของ (Barter System) ระหว่างผู้ใช้งานด้วยกันเท่านั้น ผู้ให้บริการไม่มีส่วนเกี่ยวข้อง ไม่รับประกัน และไม่ขอรับผิดชอบต่อสภาพ ความชำรุดบกพร่อง ความปลอดภัย ความแท้จริง หรือความชอบด้วยกฎหมายของสิ่งของใดๆ ที่ผู้ใช้งานนำมาแลกเปลี่ยนกันผ่านแพลตฟอร์ม ผู้ใช้งานตกลงรับความเสี่ยงในการทำธุรกรรมด้วยตนเองทั้งสิ้น

2. ระบบเหรียญเสมือนจริง (Virtual Coins) และระบบกองกลาง (Escrow)

- การใช้เหรียญ: ผู้ใช้สามารถใช้เหรียญเสมือนจริงเป็นส่วนต่างหรือสื่อกลางในการแลกเปลี่ยนได้

- การล็อกเหรียญ (Escrow): เมื่อผู้ใช้ทั้งสองฝ่ายตกลงทำธุรกรรม ระบบจะทำการหักและล็อกเหรียญเข้าสู่ระบบกองกลาง (Escrow) ชั่วคราว เพื่อป้องกันการฉ้อโกง

- การคืนเหรียญ: เหรียญในระบบกองกลางจะถูกโอนไปยังผู้รับเมื่อการแลกเปลี่ยนเสร็จสมบูรณ์ หรือจะถูกคืนกลับไปยังเจ้าของเดิมเต็มจำนวนทันที หากมีการยกเลิกข้อตกลงก่อนที่การส่งมอบจะสำเร็จและได้รับการยืนยันจากทั้งสองฝ่าย

3. การรับส่งสิ่งของและการนัดพบ

- การยืนยันตัวตน: การรับส่งสิ่งของต้องได้รับการยืนยันผ่านระบบรหัสผ่านแบบใช้ครั้งเดียว (OTP) เพื่อให้แน่ใจว่าการส่งมอบเสร็จสมบูรณ์จริง

- ความปลอดภัยในการนัดพบ: ผู้ให้บริการ ไม่มีส่วนรับผิดชอบต่อความเสียหาย บาดเจ็บ หรืออันตรายใดๆ ที่อาจเกิดขึ้นจากการนัดพบกันระหว่างผู้ใช้งาน ผู้ให้บริการขอแนะนำอย่างยิ่งให้ผู้ใช้งานนัดหมายแลกเปลี่ยนสิ่งของในสถานที่สาธารณะที่มีผู้คนพลุกพล่าน และใช้ความระมัดระวังตามความเหมาะสม

4. นโยบายระงับการใช้งานและการจัดการการฉ้อโกง

ผู้ใช้งานจะต้องให้ข้อมูลที่เป็นความจริงและกระทำการด้วยความสุจริต

หากระบบตรวจพบหรือมีการรายงานพฤติกรรมที่เข้าข่ายการฉ้อโกง หลอกลวง หรือละเมิดข้อตกลง ผู้ให้บริการมีสิทธิ์ระงับหรือยกเลิกบัญชีผู้ใช้งานนั้นๆ เป็นการถาวรและทันที โดยไม่ต้องแจ้งให้ทราบล่วงหน้า และจะไม่รับผิดชอบต่อความเสียหายหรือเหรียญที่คงเหลือในบัญชีดังกล่าว
''';

  /// Public pages (Firebase Hosting, hosting/): give these URLs to the App
  /// Store and Play Console. Keep the text below in step with privacy.html.
  static const String privacyPolicyUrl =
      'https://give-and-take-4d7d2.web.app/privacy';
  static const String termsUrl = 'https://give-and-take-4d7d2.web.app/terms';

  static const String privacyPolicy = '''
มีผลตั้งแต่วันที่ 24 พฤศจิกายน 2569 · ฉบับเต็ม: give-and-take-4d7d2.web.app/privacy

นโยบายนี้อธิบายว่าแอป Give & Take เก็บข้อมูลส่วนบุคคลอะไร นำไปใช้อย่างไร ใครเข้าถึงได้บ้าง และคุณมีสิทธิอะไร ตามพระราชบัญญัติคุ้มครองข้อมูลส่วนบุคคล พ.ศ. 2562 (PDPA)

1. ผู้ควบคุมข้อมูลและการติดต่อ
ทีมพัฒนา Give & Take ติดต่อเรื่องข้อมูลส่วนบุคคลได้ที่ support.giveandtake@gmail.com

2. ข้อมูลที่เราเก็บ
- บัญชี: อีเมล ชื่อ และวิธีเข้าสู่ระบบ (รหัสผ่านจัดการโดย Firebase Authentication เราไม่เห็นรหัสผ่านของคุณ)
- โปรไฟล์: รูป ข้อความแนะนำตัว เบอร์โทรศัพท์ (ถ้ากรอก) คณะ ชั้นปี และสถานะนักศึกษา
- ประกาศ: รูปภาพ ชื่อ รายละเอียด หมวดหมู่ สภาพ และมูลค่าเหรียญ
- ตำแหน่ง: เมื่อคุณอนุญาต จะปัดให้หยาบเหลือพื้นที่ราว 1 กิโลเมตรก่อนบันทึก พร้อมชื่ออำเภอและจังหวัด ไม่เก็บพิกัดละเอียดและไม่ติดตามตำแหน่งเบื้องหลัง
- การแลกเปลี่ยน: ข้อเสนอ แชท ดีล รหัสยืนยันการส่งมอบ (OTP) รีวิว และประวัติเหรียญ
- สิ่งที่อยากได้ และคู่แลกที่ระบบจับให้
- รายงานและความปลอดภัย: รายงานพร้อมสำเนาหลักฐาน ณ เวลาที่รายงาน (เมื่อรายงานแชท จะเก็บข้อความล่าสุดไม่เกิน 30 ข้อความ) ประวัติการระงับบัญชี และบันทึกการดำเนินการของผู้ดูแลระบบ
- อุปกรณ์: โทเค็นสำหรับส่งการแจ้งเตือน
ไม่มีโฆษณา และไม่ใช้เครื่องมือติดตามหรือวิเคราะห์พฤติกรรม

3. เราใช้ข้อมูลเพื่ออะไร
- ให้บริการ: บัญชี ประกาศ ข้อเสนอ แชท ระบบเหรียญและกองกลาง (Escrow) การส่งมอบ และรีวิว
- ส่งรูปและข้อความประกาศให้ AI ประเมินมูลค่าเหรียญเมื่อคุณขอ และใช้ข้อความประกาศกับสิ่งที่อยากได้หาคู่แลก
- ความปลอดภัยและป้องกันการโกง: พิจารณารายงาน ระงับบัญชีที่ละเมิดข้อตกลง และป้องกันการลบบัญชีแล้วสมัครใหม่เพื่อรับเหรียญซ้ำหรือหลบเลี่ยงการระงับ
- ตำแหน่งและการแจ้งเตือน: ใช้เมื่อคุณอนุญาต และถอนได้ในการตั้งค่าของเครื่อง
เราไม่ขายข้อมูลส่วนบุคคล

4. ใครเห็นหรือเข้าถึงข้อมูลได้
- ผู้ใช้คนอื่น: ชื่อ รูป ข้อความแนะนำตัว คะแนนรีวิว ประกาศ และอำเภอ จังหวัด กับระยะห่างโดยประมาณ คู่แชทเห็นข้อความในห้องนั้น แอปไม่แสดงอีเมล เบอร์โทรศัพท์ คณะ ชั้นปี หรือพิกัดของคุณ
- ผู้ดูแลระบบ: เท่าที่จำเป็นต่อการพิจารณารายงาน อ่านแชทได้เฉพาะสำเนาที่แนบมากับรายงาน
- ผู้ให้บริการที่ประมวลผลแทนเรา: Google Firebase, Google Gemini API, Google Sign-In, บริการแปลงพิกัดของระบบปฏิบัติการ และบริการส่งการแจ้งเตือนของ Apple/Google

5. การส่งข้อมูลไปต่างประเทศ
ข้อมูลเก็บบน Google Cloud ในประเทศสิงคโปร์ และบางบริการ เช่น Gemini API อาจประมวลผลในประเทศอื่น

6. ระยะเวลาเก็บและการลบบัญชี
เก็บตลอดเวลาที่มีบัญชี ลบบัญชีได้เองที่ โปรไฟล์ → ⚙ ตั้งค่า → ลบบัญชี
- ลบ: บัญชีเข้าสู่ระบบ ข้อมูลส่วนตัว ประกาศที่ยังไม่ได้แลกพร้อมรูป สิ่งที่อยากได้ ข้อเสนอที่รอตอบ และเหรียญคงเหลือ
- เก็บไว้: แชท รีวิว และประวัติการแลก (แสดงชื่อเป็น "ผู้ใช้ที่ลบบัญชีแล้ว") ค่าแฮชของอีเมลและการระงับที่ยังมีผล เพื่อป้องกันการใช้สิทธิ์ซ้ำ และรายงานกับบันทึกของผู้ดูแลระบบเท่าที่จำเป็น

7. สิทธิของคุณ
ขอเข้าถึง ขอรับสำเนา ขอแก้ไข ขอลบ ขอระงับหรือคัดค้าน ขอโอนย้ายข้อมูล ถอนความยินยอม และร้องเรียนต่อ สคส. ส่งคำขอที่ support.giveandtake@gmail.com เราจะตอบภายใน 30 วัน

8. ความปลอดภัยของข้อมูล
ข้อมูลส่งผ่านการเชื่อมต่อที่เข้ารหัสและเก็บบนระบบที่เข้ารหัสขณะจัดเก็บ สิทธิ์เข้าถึงถูกจำกัดด้วยกฎความปลอดภัย และการเปลี่ยนแปลงสำคัญทำผ่านเซิร์ฟเวอร์เท่านั้น

9. ผู้ใช้ที่ยังไม่บรรลุนิติภาวะ
กรุณาใช้งานโดยได้รับความยินยอมจากผู้ปกครอง

10. การเปลี่ยนแปลงนโยบาย
เราจะแก้วันที่มีผลด้านบน และแจ้งในแอปหากเป็นการเปลี่ยนแปลงสำคัญ
''';

  static const String termsOfServiceEn = '''
1. General terms and the provider's role
"Give & Take" ("the provider") is only a platform that helps users contact each other and trade items (a barter system). The provider is not a party to any trade and does not guarantee, or accept responsibility for, the condition, defects, safety, authenticity or legality of any item users trade through the platform. Users take on all the risk of their own trades.

2. Virtual Coins and escrow

- Using Coins: users can use virtual Coins to make up a difference in value, or as a medium of exchange.

- Holding Coins (escrow): when both users agree to a trade, the system takes the Coins and holds them in escrow for the time being, to prevent fraud.

- Returning Coins: Coins in escrow go to the receiver when the trade is completed, or straight back to their owner in full if the deal is cancelled before the handover is completed and confirmed by both sides.

3. Handover and meeting up

- Confirmation: each handover must be confirmed with a one-time code (OTP) so that the handover really happened.

- Safety when meeting: the provider is not responsible for any loss, injury or harm that may come from users meeting each other. We strongly recommend meeting in busy public places and taking sensible care.

4. Suspension and fraud

Users must give true information and act in good faith.

If the system detects, or someone reports, behaviour that looks like fraud, deception or a breach of these terms, the provider may suspend or close that account permanently and immediately, without notice, and is not responsible for any loss or for Coins left in that account.
''';

  static const String privacyPolicyEn = '''
Effective 24 November 2026 · Full version (Thai): give-and-take-4d7d2.web.app/privacy

This policy explains what personal data the Give & Take app collects, how it is used, who can see it and what your rights are under Thailand's Personal Data Protection Act B.E. 2562 (PDPA). The Thai version is the original; this is a translation.

1. Data controller and contact
The Give & Take team. Contact us about personal data at support.giveandtake@gmail.com

2. What we collect
- Account: email, name and sign-in method (passwords are handled by Firebase Authentication; we never see yours)
- Profile: photo, bio, phone number (if you add one), faculty, year and student status
- Listings: photos, title, description, category, condition and Coin value
- Location: when you allow it, rounded to an area of about 1 km before saving, with the district and province. We don't keep exact coordinates or track you in the background
- Trades: offers, chats, deals, handover codes (OTP), reviews and Coin history
- Your wishes and the matches found for them
- Reports and safety: reports with a copy of the evidence at the time (for a chat, up to the last 30 messages), suspension history and admin action logs
- Device: a token for sending notifications
No ads, and no tracking or behaviour analytics tools.

3. How we use it
- To run the service: accounts, listings, offers, chat, Coins and escrow, handover and reviews
- To send listing photos and text to AI for a Coin estimate when you ask, and to use listing text and your wishes to find matches
- Safety and fraud prevention: reviewing reports, suspending accounts that break the terms, and stopping people from deleting and re-creating accounts to get Coins again or to dodge a suspension
- Location and notifications: only when you allow them; you can turn them off in your phone settings
We don't sell personal data.

4. Who can see it
- Other users: your name, photo, bio, review score, listings, district and province, and a rough distance. Chat partners see the messages in that chat. The app doesn't show your email, phone, faculty, year or coordinates
- Admins: only as needed to review reports, and they can read chats only from the copy attached to a report
- Services that process data for us: Google Firebase, Google Gemini API, Google Sign-In, your phone's geocoding service, and Apple/Google notification services

5. Transfers abroad
Data is stored on Google Cloud in Singapore, and some services such as the Gemini API may process it in other countries.

6. How long we keep it, and deleting your account
We keep data while you have an account. You can delete your account yourself in Profile → ⚙ Settings → Delete account
- Deleted: your sign-in account, personal info, listings not yet traded with their photos, your wishes, pending offers and remaining Coins
- Kept: chats, reviews and trade history (shown as "Deleted user"), a hash of your email and any active suspension, to prevent reuse, and reports and admin logs as needed

7. Your rights
You can ask to access, get a copy of, correct, delete, restrict or object to the use of your data, move your data, withdraw consent, and complain to the PDPC. Send requests to support.giveandtake@gmail.com; we reply within 30 days.

8. Security
Data travels over encrypted connections and is stored encrypted. Access is limited by security rules, and important changes only happen on the server.

9. Minors
Please use the app with a parent's or guardian's consent.

10. Changes
We'll update the effective date above and tell you in the app about important changes.
''';
}