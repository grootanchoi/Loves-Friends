class Person {
  const Person(
    this.id,
    this.name,
    this.age,
    this.photo,
    this.bio,
    this.interests, {
    this.city = 'TP. Hồ Chí Minh',
    this.job = '',
    this.prompt = '',
    this.mode = 'both',
    this.km,
  });
  final String id, name, photo, bio, city, job, prompt, mode;
  final int age;
  final int? km;
  final List<String> interests;
  factory Person.fromMap(Map<String, dynamic> m) => Person(
    m['id'],
    m['name'],
    m['age'],
    m['photo'],
    m['bio'],
    List<String>.from(m['interests']),
    city: m['city'],
    job: m['job'],
    prompt: m['prompt'],
    mode: m['mode'],
    km: m['km'],
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'age': age,
    'photo': photo,
    'bio': bio,
    'city': city,
    'job': job,
    'prompt': prompt,
    'interests': interests,
    'mode': mode,
  };
}

const people = [
  Person(
    'mai',
    'Minh Anh',
    24,
    'assets/photos/1382731.jpg',
    'Mình thích những sáng cà phê chậm, chụp ảnh bằng máy film và tìm một góc xanh giữa Sài Gòn. Rất vui nếu có người cùng đi dạo cuối tuần.',
    ['Cà phê', 'Nhiếp ảnh', 'Du lịch'],
    km: 3,
    job: 'Thiết kế đồ họa',
    prompt:
        'Ghé một tiệm hoa nhỏ, rồi cùng chọn một quán cà phê chưa ai từng đến.',
  ),
  Person(
    'nam',
    'Hoàng Nam',
    27,
    'assets/photos/2379004.jpg',
    'Ngày thường viết code, cuối tuần chạy bộ và nấu ăn cho bạn bè.',
    ['Chạy bộ', 'Ẩm thực', 'Âm nhạc'],
    km: 5,
    job: 'Lập trình viên',
    prompt: 'Một buổi sáng chạy bộ ven sông và hai ly cà phê sữa.',
    mode: 'date',
  ),
  Person(
    'linh',
    'Gia Linh',
    23,
    'assets/photos/1036622.jpg',
    'Luôn mang theo một cuốn sổ và sẵn sàng thử một điều mới.',
    ['Hội họa', 'Cà phê', 'Sách'],
    km: 7,
    job: 'Minh họa',
    prompt: 'Dạo quanh một triển lãm nhỏ rồi trao đổi những bức ký họa.',
  ),
  Person(
    'alex',
    'Alex',
    26,
    'assets/photos/1681010.jpg',
    'Mình đang tìm đồng đội cho những buổi chơi bóng và đi nghe nhạc.',
    ['Thể thao', 'Âm nhạc'],
    km: 4,
    job: 'Sản xuất âm nhạc',
    prompt: 'Đi nghe một ban nhạc indie diễn live.',
    mode: 'friend',
  ),
  Person(
    'mia',
    'Mia',
    25,
    'assets/photos/1858175.jpg',
    'Thích những chuyến đi ngẫu hứng và các quán ăn trong hẻm.',
    ['Du lịch', 'Ẩm thực'],
    km: 9,
    job: 'Biên tập viên',
    prompt: 'Cùng đi chợ và tự làm một bữa tối.',
  ),
  Person(
    'leo',
    'Leo',
    29,
    'assets/photos/220453.jpg',
    'Tìm bạn mê đọc sách và chơi cờ vào chiều chủ nhật.',
    ['Sách', 'Cờ vua'],
    km: 12,
    job: 'Giáo viên',
    prompt: 'Đổi cho nhau hai cuốn sách yêu thích.',
  ),
];
const demoMe = Person(
  'me',
  'An',
  25,
  'assets/photos/1239291.jpg',
  'Thích khám phá những điều mới mẻ.',
  ['Cà phê', 'Du lịch'],
  job: 'Sáng tạo nội dung',
  prompt: 'Cùng khám phá một góc phố mới.',
);
const demoLikesMe = {'mai', 'alex', 'mia'};

class ChatLine {
  const ChatLine(this.text, this.mine, this.time);
  final String text;
  final bool mine;
  final DateTime time;
  Map<String, dynamic> toMap() => {
    'body': text,
    'mine': mine,
    'time': time.toIso8601String(),
  };
  factory ChatLine.fromMap(Map<String, dynamic> m) =>
      ChatLine(m['body'], m['mine'], DateTime.parse(m['time']).toLocal());
}
