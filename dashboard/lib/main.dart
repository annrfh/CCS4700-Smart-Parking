import 'package:flutter/material.dart';
import 'mqtt_service.dart';

void main() {
  runApp(const SmartParkApp());
}

const Color navy = Color(0xFF172033);
const Color background = Color(0xFFF5F7FB);
const Color primary = Color(0xFF4169E1);
const Color green = Color(0xFF16A36A);
const Color red = Color(0xFFE05252);
const Color muted = Color(0xFF778196);

class SmartParkApp extends StatelessWidget {
  const SmartParkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartPark',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
      ),
      home: const SmartParkHome(),
    );
  }
}

class SmartParkHome extends StatefulWidget {
  const SmartParkHome({super.key});

  @override
  State<SmartParkHome> createState() => _SmartParkHomeState();
}

class _SmartParkHomeState extends State<SmartParkHome> {
  int selectedIndex = 0;

  final MqttService mqtt = MqttService();

  @override
  void initState() {
    super.initState();
    mqtt.addListener(() {
      if (mounted) setState(() {});
    });
    mqtt.connect();
  }

  @override
  void dispose() {
    mqtt.dispose();
    super.dispose();
  }

  // Slot state now comes from the ESP32 through MQTT
  List<bool> get parkingSpaces => [
        mqtt.slot1 == 'OCCUPIED',
        mqtt.slot2 == 'OCCUPIED',
      ];

  final List<String> activities = [
    'P01 - Space available',
    'P02 - Space available',
  ];

  bool notificationsEnabled = true;
  bool automaticDetection = true;

  int get totalSpaces => parkingSpaces.length;

  int get occupiedSpaces =>
      parkingSpaces.where((space) => space).length;

  int get availableSpaces => mqtt.available ?? (totalSpaces - occupiedSpaces);

  double get occupancyRate =>
      totalSpaces == 0 ? 0 : occupiedSpaces / totalSpaces * 100;

  final List<String> menuItems = [
    'Dashboard',
    'Parking Spaces',
    'Analytics',
    'Settings',
  ];

  final List<IconData> menuIcons = [
    Icons.dashboard_rounded,
    Icons.local_parking_rounded,
    Icons.analytics_rounded,
    Icons.settings_rounded,
  ];

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void showSpaceDetails(int index) {
    bool occupied = parkingSpaces[index];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Parking P${(index + 1).toString().padLeft(2, '0')}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              occupied
                  ? Icons.directions_car_rounded
                  : Icons.local_parking_rounded,
              size: 55,
              color: occupied ? red : green,
            ),
            const SizedBox(height: 15),
            Text(
              occupied ? 'Occupied' : 'Available',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: occupied ? red : green,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Parking space status',
              style: TextStyle(color: muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget buildPage() {
    switch (selectedIndex) {
      case 0:
        return dashboardPage();
      case 1:
        return parkingPage();
      case 2:
        return analyticsPage();
      case 3:
        return settingsPage();
      default:
        return dashboardPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool compact = constraints.maxWidth < 850;

        return Scaffold(
          body: Row(
            children: [
              // SIDEBAR
              Container(
                width: compact ? 75 : 235,
                color: navy,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 25,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.local_parking_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                        if (!compact) ...[
                          const SizedBox(width: 10),
                          const Text(
                            'SmartPark',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 45),

                    if (!compact)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 12, bottom: 15),
                          child: Text(
                            'MAIN MENU',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),

                    ...List.generate(menuItems.length, (index) {
                      bool selected = selectedIndex == index;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Tooltip(
                          message: menuItems[index],
                          child: InkWell(
                            onTap: () => changePage(index),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFF344A70)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: compact
                                    ? MainAxisAlignment.center
                                    : MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    menuIcons[index],
                                    color: selected
                                        ? Colors.white
                                        : Colors.white60,
                                    size: 21,
                                  ),
                                  if (!compact) ...[
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        menuItems[index],
                                        style: TextStyle(
                                          color: selected
                                              ? Colors.white
                                              : Colors.white70,
                                          fontWeight: selected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    const Spacer(),

                    if (!compact)
                      const Text(
                        'SMART PARKING SYSTEM',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                        ),
                      ),
                  ],
                ),
              ),

              // MAIN CONTENT
              Expanded(
                child: Column(
                  children: [
                    // TOP BAR
                    Container(
                      height: 72,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                      ),
                      color: Colors.white,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              menuItems[selectedIndex],
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.circle,
                            size: 10,
                            color: mqtt.connected ? green : red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            mqtt.connected
                                ? 'Connected to broker'
                                : mqtt.statusMessage,
                            style: TextStyle(
                              color: mqtt.connected ? green : red,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 20),
                          const CircleAvatar(
                            backgroundColor: Color(0xFFE9EEFA),
                            child: Icon(
                              Icons.person,
                              color: navy,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(25),
                        child: buildPage(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // DASHBOARD PAGE
  Widget dashboardPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome to SmartPark',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Monitor your two parking spaces, P01 and P02, at a glance.',
          style: TextStyle(color: muted),
        ),

        const SizedBox(height: 25),

        LayoutBuilder(
          builder: (context, constraints) {
            int columns = constraints.maxWidth > 850 ? 4 : 2;

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.65,
              children: [
                statCard(
                  'Total Spaces',
                  '$totalSpaces',
                  Icons.local_parking,
                  primary,
                ),
                statCard(
                  'Occupied',
                  '$occupiedSpaces',
                  Icons.directions_car,
                  red,
                ),
                statCard(
                  'Available',
                  '$availableSpaces',
                  Icons.check_circle,
                  green,
                ),
                statCard(
                  'Occupancy Rate',
                  '${occupancyRate.toStringAsFixed(0)}%',
                  Icons.pie_chart,
                  Colors.orange,
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 25),

        gateCard(),

        const SizedBox(height: 25),

        sectionTitle('Parking Space Overview'),

        const SizedBox(height: 15),

        parkingGrid(),

        const SizedBox(height: 25),

        sectionTitle('Recent Activity'),

        const SizedBox(height: 15),

        activityList(),
      ],
    );
  }

  // ENTRANCE BARRIER CARD
  Widget gateCard() {
    final gate = mqtt.gate;
    final known = gate == 'OPEN' || gate == 'CLOSED';
    final isOpen = gate == 'OPEN';
    final color = !known ? muted : (isOpen ? green : red);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Icon(
            isOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
            color: color,
            size: 30,
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Entrance Barrier',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 4),
              Text(
                known ? gate : 'Waiting for data',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // PARKING SPACES PAGE
  Widget parkingPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Parking Space Management'),
        const SizedBox(height: 8),
        const Text(
          'Manage parking spaces P01 and P02.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 25),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            smallSummary('Total', totalSpaces, primary),
            smallSummary('Occupied', occupiedSpaces, red),
            smallSummary('Available', availableSpaces, green),
          ],
        ),

        const SizedBox(height: 25),

        parkingGrid(),
      ],
    );
  }

  // PARKING GRID
  Widget parkingGrid() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            spacing: 20,
            runSpacing: 10,
            children: [
              LegendItem(color: red, label: 'Occupied'),
              LegendItem(color: green, label: 'Available'),
            ],
          ),
          const SizedBox(height: 25),

          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: List.generate(parkingSpaces.length, (index) {
              return ParkingSpaceCard(
                number: index + 1,
                occupied: parkingSpaces[index],
                onTap: () => showSpaceDetails(index),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ANALYTICS PAGE
  Widget analyticsPage() {
    final values = [50.0, 100.0, 50.0, 50.0, 0.0, 100.0, 50.0];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Parking Analytics'),
        const SizedBox(height: 8),
        const Text(
          'Overview of parking space usage.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 25),

        statCard(
          'Current Occupancy',
          '${occupancyRate.toStringAsFixed(0)}%',
          Icons.analytics,
          primary,
        ),

        const SizedBox(height: 25),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weekly Occupancy Overview',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                height: 210,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (index) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${values[index].toInt()}%',
                              style: const TextStyle(
                                fontSize: 11,
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: values[index] / 100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: primary,
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              days[index],
                              style: const TextStyle(
                                fontSize: 11,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Weekly chart values are illustrative sample data.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }

  // SETTINGS PAGE
  Widget settingsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('System Settings'),
        const SizedBox(height: 8),
        const Text(
          'Manage your SmartPark configuration.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 25),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Automatic Detection'),
                subtitle: const Text(
                  'Enable automatic parking status detection.',
                ),
                value: automaticDetection,
                activeThumbColor: green,
                onChanged: (value) {
                  setState(() {
                    automaticDetection = value;
                  });
                },
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Notifications'),
                subtitle: const Text(
                  'Enable system notifications.',
                ),
                value: notificationsEnabled,
                activeThumbColor: green,
                onChanged: (value) {
                  setState(() {
                    notificationsEnabled = value;
                  });
                },
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.memory, color: primary),
                title: Text('Hardware'),
                subtitle: Text('ESP32 + Ultrasonic Sensors'),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.wifi, color: primary),
                title: Text('Communication'),
                subtitle: Text('Not connected yet'),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.storage, color: primary),
                title: Text('Database'),
                subtitle: Text('Not connected yet'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // RECENT ACTIVITY LIST
  Widget activityList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        children: activities.take(5).map((activity) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                const Icon(
                  Icons.history,
                  color: primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(activity)),
                const Text(
                  'Demo',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: navy,
      ),
    );
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget smallSummary(String title, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 14,
      ),
      decoration: cardDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 10),
          Text(title),
          const SizedBox(width: 8),
          Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.025),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}

// PARKING SPACE CARD
class ParkingSpaceCard extends StatelessWidget {
  final int number;
  final bool occupied;
  final VoidCallback onTap;

  const ParkingSpaceCard({
    super.key,
    required this.number,
    required this.occupied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color color = occupied ? red : green;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        width: 105,
        height: 105,
        decoration: BoxDecoration(
          color: occupied
              ? const Color(0xFFFFEEEE)
              : const Color(0xFFE9F8EF),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: occupied
                ? const Color(0xFFFFCCCC)
                : const Color(0xFFBCE8CB),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              occupied
                  ? Icons.directions_car_rounded
                  : Icons.local_parking_rounded,
              color: color,
              size: 30,
            ),
            const SizedBox(height: 6),
            Text(
              'P${number.toString().padLeft(2, '0')}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            Text(
              occupied ? 'Occupied' : 'Available',
              style: TextStyle(
                color: color,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PARKING LEGEND
class LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const LegendItem({
    super.key,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, color: color, size: 11),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }
}