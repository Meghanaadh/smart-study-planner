import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  Map<String, double> studyData = {};
  DateTime examDate = DateTime.now().add(const Duration(days: 30));

  double targetHours = 120;
  double averageDailyGoal = 4;

  String todayKey() {
    DateTime now = DateTime.now();
    return "${now.year}-${now.month}-${now.day}";
  }

  double get totalHours =>
      studyData.values.fold(0, (sum, value) => sum + value);

  int get daysLeft => examDate.difference(DateTime.now()).inDays;

  double get remainingHours => targetHours - totalHours;

  double get requiredPerDay {
    if (daysLeft <= 0) return 0;
    return remainingHours / daysLeft;
  }

  double get yesterdayHours {
    DateTime y = DateTime.now().subtract(const Duration(days: 1));
    String key = "${y.year}-${y.month}-${y.day}";
    return studyData[key] ?? 0;
  }

  double get improvedGoal => yesterdayHours * 1.01;

  void addHours(double hours) {
    setState(() {
      String key = todayKey();
      studyData[key] = (studyData[key] ?? 0) + hours;
    });
  }

  void pickExamDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: examDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        examDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      DashboardPage(
        examDate: examDate,
        daysLeft: daysLeft,
        totalHours: totalHours,
        remainingHours: remainingHours,
        requiredPerDay: requiredPerDay,
        averageDailyGoal: averageDailyGoal,
        onAdd: addHours,
        onPickDate: pickExamDate,
        onTargetChange: (val) {
          setState(() => targetHours = val);
        },
        onAverageChange: (val) {
          setState(() => averageDailyGoal = val);
        },
      ),
      ProgressPage(studyData: studyData, improvedGoal: improvedGoal),
    ];

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() => selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: "Progress",
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final DateTime examDate;
  final int daysLeft;
  final double totalHours;
  final double remainingHours;
  final double requiredPerDay;
  final double averageDailyGoal;

  final Function(double) onAdd;
  final VoidCallback onPickDate;
  final Function(double) onTargetChange;
  final Function(double) onAverageChange;

  DashboardPage({
    super.key,
    required this.examDate,
    required this.daysLeft,
    required this.totalHours,
    required this.remainingHours,
    required this.requiredPerDay,
    required this.averageDailyGoal,
    required this.onAdd,
    required this.onPickDate,
    required this.onTargetChange,
    required this.onAverageChange,
  });

  final TextEditingController studyController = TextEditingController();
  final TextEditingController targetController = TextEditingController();
  final TextEditingController avgController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff141E30), Color(0xff243B55)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Card(
                color: Colors.white,
                child: ListTile(
                  title: const Text("Exam Date"),
                  subtitle: Text(
                    "${examDate.day}/${examDate.month}/${examDate.year}",
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: onPickDate,
                  ),
                ),
              ),

              buildCard("Days Left", "$daysLeft"),
              buildCard(
                "Total Studied",
                "${totalHours.toStringAsFixed(1)} hrs",
              ),
              buildCard(
                "Remaining Hours",
                "${remainingHours.toStringAsFixed(1)} hrs",
              ),
              buildCard(
                "Required Per Day",
                "${requiredPerDay.toStringAsFixed(1)} hrs",
              ),
              buildCard(
                "Average Daily Goal",
                "${averageDailyGoal.toStringAsFixed(1)} hrs",
              ),

              const SizedBox(height: 20),

              TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Set Target Total Hours",
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (val) {
                  onTargetChange(double.tryParse(val) ?? 120);
                },
              ),

              const SizedBox(height: 15),

              TextField(
                controller: avgController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Set Average Study Per Day",
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (val) {
                  onAverageChange(double.tryParse(val) ?? 4);
                },
              ),

              const SizedBox(height: 15),

              TextField(
                controller: studyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Enter Today's Study Hours",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: () {
                  double hours = double.tryParse(studyController.text) ?? 0;
                  onAdd(hours);
                  studyController.clear();
                },
                child: const Text("Add Study"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCard(String title, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class ProgressPage extends StatelessWidget {
  final Map<String, double> studyData;
  final double improvedGoal;

  const ProgressPage({
    super.key,
    required this.studyData,
    required this.improvedGoal,
  });

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = [];
    int index = 0;

    studyData.forEach((key, value) {
      spots.add(FlSpot(index.toDouble(), value));
      index++;
    });

    return Scaffold(
      appBar: AppBar(title: const Text("Progress & 1% Growth")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "1% Improved Goal: ${improvedGoal.toStringAsFixed(2)} hrs",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(spots: spots, isCurved: true, barWidth: 3),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
