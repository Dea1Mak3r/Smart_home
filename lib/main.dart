import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'api_service.dart';

void main() {
  runApp(const SmartHomeApp());
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Умный дом',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// 1. Экран входа
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Метод входа
  void _login() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
      );
    }
  }

  // Имитация биометрического входа
  void _bioLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Имитация биометрического входа...')),
    );
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
      );
    });
  }

  // Рисуем интерфейс
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value!.contains('@') ? null : 'Некорректный email',
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Пароль'),
                obscureText: true,
                validator: (value) => value!.length >= 6 ? null : 'Минимум 6 символов',
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _login, child: const Text('Войти')),
              TextButton(onPressed: _bioLogin, child: const Icon(Icons.fingerprint, size: 50)),
            ],
          ),
        ),
      ),
    );
  }
}


List<Device> globalDevices = [
  Device(id: '1', name: 'Свет в гостиной', type: DeviceType.light, room: 'Гостиная', isOn: true),
  Device(id: '2', name: 'Умная розетка', type: DeviceType.socket, room: 'Кухня', isOn: false),
];

// Главный экран и навигация
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const RoomsScreen(),
    const StatisticsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.room), label: 'Комнаты'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Статистика'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Настройки'),
        ],
      ),
    );
  }
}

// Главный экран
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _toggleDevice(Device device) async {
    setState(() {
      device.isOn = !device.isOn;
    });
    await ApiService.postDevice(device.toJson());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой умный дом'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddDeviceScreen()),
            ).then((_) => setState(() {})),
          ),
          IconButton(
            icon: const Icon(Icons.play_arrow),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ScenarioScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.schedule),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ScheduleScreen()),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: globalDevices.length,
        itemBuilder: (context, index) {
          final device = globalDevices[index];
          return ListTile(
            leading: Icon(_getIcon(device.type)),
            title: Text(device.name),
            subtitle: Text('${device.room} • ${device.isOn ? "Вкл" : "Выкл"}'),
            trailing: Switch(
              value: device.isOn,
              onChanged: (val) => _toggleDevice(device),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DeviceDetailScreen(device: device)),
            ).then((_) => setState(() {})),
          );
        },
      ),
    );
  }

  IconData _getIcon(DeviceType type) {
    switch (type) {
      case DeviceType.light: return Icons.lightbulb;
      case DeviceType.socket: return Icons.power;
      case DeviceType.thermostat: return Icons.thermostat;
      case DeviceType.camera: return Icons.videocam;
    }
  }
}

// Экран добавления устройства
class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _room = '';
  DeviceType _type = DeviceType.light;

  // При нажатии кнопки
  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final newDevice = Device(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _name,
        type: _type,
        room: _room,
      );
      globalDevices.add(newDevice);
      // Отправка на сервер
      await ApiService.postDevice(newDevice.toJson());
      // Возврат на HomeScreen
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Добавить устройство')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Название'),
              validator: (v) => v!.isEmpty ? 'Введите название' : null,
              onSaved: (v) => _name = v!,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Комната'),
              onSaved: (v) => _room = v!,
            ),
            const SizedBox(height: 16),
            const Text('Тип устройства:'),
            RadioListTile(
              title: const Text('Свет'),
              value: DeviceType.light,
              groupValue: _type,
              // Кладём в v значение, которое выбрали (было light, нажали socket - стало socket) и обновляем UI
              onChanged: (v) => setState(() => _type = v!),
            ),
            RadioListTile(
              title: const Text('Розетка'),
              value: DeviceType.socket,
              groupValue: _type,
              onChanged: (v) => setState(() => _type = v!),
            ),
            RadioListTile(
              title: const Text('Термостат'),
              value: DeviceType.thermostat,
              groupValue: _type,
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 20),
            // Вызываем _submit при нажатии
            ElevatedButton(onPressed: _submit, child: const Text('Добавить')),
          ],
        ),
      ),
    );
  }
}

// Экран детализации по устройству
class DeviceDetailScreen extends StatefulWidget {
  final Device device;
  // Без device экран не создастся
  const DeviceDetailScreen({super.key, required this.device});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

// Юзаем миксин для анимации (анимация будет только тогда, когда виджет активен)
class _DeviceDetailScreenState extends State<DeviceDetailScreen> with SingleTickerProviderStateMixin {
  // Контроллер анимацией
  late AnimationController _controller;
  // Что именно анимируем
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // Используем этот экран как источник времени
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    // Если устройство включено - анимируем
    if (widget.device.isOn) _controller.repeat(reverse: true);
  }

  // Освобождаем память
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Отправляем изменения на сервер
  void _save() async {
    await ApiService.patchDevice(widget.device.id, {'isOn': widget.device.isOn, 'value': widget.device.value});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Настройки сохранены')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.device.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              // Вызываем анимацию
              scale: _animation,
              child: Icon(
                widget.device.isOn ? Icons.power : Icons.power_off,
                size: 100,
                color: widget.device.isOn ? Colors.green : Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            SwitchListTile(
              title: const Text('Статус'),
              value: widget.device.isOn,
              onChanged: (val) {
                setState(() {
                  widget.device.isOn = val;
                  if (val) _controller.repeat(reverse: true); else _controller.stop();
                });
              },
            ),
            if (widget.device.type == DeviceType.thermostat || widget.device.type == DeviceType.light)
              Column(
                children: [
                  Text('Значение: ${widget.device.value.toInt()}'),
                  Slider(
                    value: widget.device.value,
                    min: 0,
                    max: 100,
                    onChanged: (val) => setState(() => widget.device.value = val),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Сохранить PATCH')),
          ],
        ),
      ),
    );
  }
}

// Экран сценариев
class ScenarioScreen extends StatefulWidget {
  const ScenarioScreen({super.key});

  @override
  State<ScenarioScreen> createState() => _ScenarioScreenState();
}

class _ScenarioScreenState extends State<ScenarioScreen> {
  final _nameController = TextEditingController();
  // Список действий сценария
  List<String> actions = [];

  void _addAction() async {
    // Всплывашка
    String? action = await showDialog<String>(
      context: context,
      builder: (context) {
        String input = '';
        return AlertDialog(
          title: const Text('Добавить действие'),
          // Сохраняем ввод юзера в input
          content: TextField(onChanged: (v) => input = v),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
            TextButton(onPressed: () => Navigator.pop(context, input), child: const Text('Добавить')),
          ],
        );
      },
    );
    if (action != null && action.isNotEmpty) {
      setState(() => actions.add(action));
    }
  }

  void _saveScenario() async {
    if (_nameController.text.isNotEmpty && actions.isNotEmpty) {
      await ApiService.postScenario({'name': _nameController.text, 'actions': actions});
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Создать сценарий')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Название сценария')),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: actions.length,
                itemBuilder: (context, index) => ListTile(title: Text(actions[index])),
              ),
            ),
            ElevatedButton(onPressed: _addAction, child: const Text('Добавить действие (Если-То)')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _saveScenario, child: const Text('Сохранить сценарий')),
          ],
        ),
      ),
    );
  }
}

// Экран расписаний
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  TimeOfDay _time = TimeOfDay.now();
  List<int> _days = [];
  Device? _selectedDevice;

  // Системный выбор времени
  void _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _saveSchedule() {
    if (_selectedDevice != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Расписание активно')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Расписание')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButton<Device>(
            hint: const Text('Выбрать устройство'),
            value: _selectedDevice,
            onChanged: (v) => setState(() => _selectedDevice = v),
            // Превращаем список устройств в дроп-даун элементы
            items: globalDevices.map((d) => DropdownMenuItem(value: d, child: Text(d.name))).toList(),
          ),
          ListTile(
            title: Text('Время: ${_time.format(context)}'),
            trailing: const Icon(Icons.access_time),
            onTap: _pickTime,
          ),
          const Divider(),
          const Text('Дни недели:'),
          // Создаём 7 элементов
          ...List.generate(7, (index) {
            final day = index + 1;
            return CheckboxListTile(
              title: Text(_getDayName(day)),
              // Если день в списке - галочка стоит
              value: _days.contains(day),
              // Если ставим галочку - день добавляется и наоборот
              onChanged: (val) {
                setState(() {
                  if (val!) _days.add(day); else _days.remove(day);
                });
              },
            );
          }),
          ElevatedButton(onPressed: _saveSchedule, child: const Text('Создать расписание')),
        ],
      ),
    );
  }

  String _getDayName(int day) {
    return ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'][day - 1];
  }
}

// Экран статистики
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late Future<List<double>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = ApiService.fetchStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Статистика потребления')),
      body: FutureBuilder<List<double>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return const Center(child: Text('Ошибка загрузки'));

          final data = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Text('Потребление за неделю (кВт)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                Expanded(
                  child: LineChart(
                    LineChartData(
                      lineBarsData: [
                        LineChartBarData(
                          // Точки (x;y) - пары индекс-значение
                          spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 4,
                          belowBarData: BarAreaData(show: true, color: Colors.blue.withOpacity(0.3)),
                        ),
                      ],
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => setState(() => _statsFuture = ApiService.fetchStatistics()),
                  child: const Text('Обновить'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Экран комнат
class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rooms = globalDevices.map((d) => d.room).toSet().toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Комнаты')),
      body: ListView.builder(
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return ListTile(
            title: Text(room),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RoomDetailScreen(room: room),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Устройства в выбранной комнате
class RoomDetailScreen extends StatelessWidget {
  final String room;
  const RoomDetailScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    // Фильтрация по устройствам в комнате
    final devices = globalDevices.where((d) => d.room == room).toList();
    return Scaffold(
      appBar: AppBar(title: Text(room)),
      body: ListView.builder(
        itemCount: devices.length,
        // Создаём каждый элемент списка
        itemBuilder: (context, index) {
          final d = devices[index];
          return ListTile(
            title: Text(d.name),
            subtitle: Text(d.isOn ? 'Вкл' : 'Выкл'),
          );
        },
      ),
    );
  }
}

// Экран настроек
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Уведомления включены по дефолту
  bool _notifications = true;

  // Режим "Вне дома"
  void _awayMode() {
    setState(() {
      for (var d in globalDevices) {
        d.isOn = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Режим "Вне дома" активирован. Все устройства выключены.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Сам переключатель
            SwitchListTile(
              title: const Text('Уведомления'),
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            const Divider(),
            ListTile(
              title: const Text('Режим "Вне дома"'),
              subtitle: const Text('Выключить все устройства одним нажатием'),
              trailing: const Icon(Icons.exit_to_app, color: Colors.red),
              onTap: _awayMode,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
              child: const Text('Выйти из аккаунта'),
            ),
          ],
        ),
      ),
    );
  }
}
