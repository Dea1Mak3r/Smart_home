enum DeviceType { light, socket, thermostat, camera }

class Device {
  final String id;
  String name;
  DeviceType type;
  String room;
  bool isOn;
  double value; // e.g., temperature or brightness

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.value = 0.0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.toString(),
    'room': room,
    'isOn': isOn,
    'value': value,
  };
}

class Scenario {
  final String id;
  final String name;
  final List<String> actions;

  Scenario({required this.id, required this.name, required this.actions});
}

class DeviceSchedule {
  final String id;
  final String deviceId;
  final String deviceName;
  final String time;
  final List<int> days; // 1-7

  DeviceSchedule({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.time,
    required this.days,
  });
}
