import 'user.dart';
import 'user_repository.dart';
import '../../core/api/api_exception.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail; // позволит имитировать ошибку соединения
  final Duration
  delay; // позволит имитировать ожидание ответа. По умолчанию задержка нулевая

  final List<User> _users = [
    _demoUser(1, 'Ava Stone', 'Springfield'),
    _demoUser(2, 'Leo Park', 'Riverton'),
  ];

  static User _demoUser(int id, String name, String city) => User(
    id: id,
    name: name,
    username: 'demo$id',
    email: 'demo$id@example.com',
    phone: '555-0100',
    address: Address(
      street: 'Main Street',
      suite: '1',
      city: city,
      zipcode: '00000',
      geo: const Geo(lat: 0, lng: 0),
    ),
    company: (name: 'Demo', catchPhrase: 'Sample data'),
    companyBs: 'Software',
  );

  @override
  Future<UsersResult> getAll() async {
    await _respond();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _respond();
    return _users.firstWhere(
      (user) => user.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _respond();
    final created = User.fromJson({
      ...draft.toJson(),
      'id': _users.last.id + 1,
    });
    _users.add(created);
    return created;
  }

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    if (fail) {
      throw const NoConnectionException();
    }
  }
}
