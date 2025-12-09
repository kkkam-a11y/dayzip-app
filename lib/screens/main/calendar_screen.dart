import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart'; // 그래프 패키지
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/diary_entry.dart';
import '../diary/diary_write_screen.dart';
import '../test_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // 캘린더 설정
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // 그래프 기간 설정 (이번 주 월~일)
  late DateTimeRange _chartDateRange;

  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;

    // 초기 그래프 기간: 이번 주 월요일 ~ 일요일
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final sunday = now.add(Duration(days: 7 - now.weekday));
    _chartDateRange = DateTimeRange(
      start: DateTime(monday.year, monday.month, monday.day),
      end: DateTime(sunday.year, sunday.month, sunday.day),
    );
  }

  // ⚠️ [수정됨] 글자(emotion)를 받아서 그래프 점수(double)로 변환
  double _getMoodScore(String emotion) {
    switch (emotion) {
      case 'happy':
        return 5.0; // 행복
      case 'calm':
        return 3.0; // 평온
      case 'neutral':
        return 3.0; // 보통
      case 'tired':
        return 2.0; // 피곤
      case 'sad':
        return 1.0; // 슬픔
      case 'angry':
        return 1.0; // 화남
      default:
        return 3.0;
    }
  }

  // ⚠️ [수정됨] 글자(emotion)를 받아서 이모티콘(String)으로 변환
  String _getMoodEmoji(String emotion) {
    switch (emotion) {
      case 'happy':
        return '🥰';
      case 'calm':
        return '😌';
      case 'neutral':
        return '😐';
      case 'tired':
        return '😴';
      case 'sad':
        return '😭';
      case 'angry':
        return '😡';
      default:
        return '😐';
    }
  }

  // 기간 설정 팝업
  Future<void> _pickDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _chartDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF81C784),
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _chartDateRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('나만의 꼬박 일기',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // 🧪 실험실
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const TestScreen())),
          ),
          // 🚪 로그아웃
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async => await _authService.signOut(),
          ),
        ],
      ),

      // 🔥 파이어베이스 데이터 연결!
      body: StreamBuilder<List<DiaryEntry>>(
        stream: user != null
            ? _firestoreService.getDiariesStream(user.uid)
            : const Stream.empty(),
        builder: (context, snapshot) {
          final diaries = snapshot.data ?? [];

          // 1. 특정 날짜 일기 가져오기 함수
          List<DiaryEntry> _getEventsForDay(DateTime day) {
            return diaries
                .where((diary) => isSameDay(diary.date, day))
                .toList();
          }

          // 2. 그래프 데이터 생성 (FlSpot)
          List<FlSpot> chartSpots = [];
          int dayCount = _chartDateRange.duration.inDays + 1;
          for (int i = 0; i < dayCount; i++) {
            final checkDay = _chartDateRange.start.add(Duration(days: i));

            final entries = diaries.where((e) => isSameDay(e.date, checkDay));
            if (entries.isNotEmpty) {
              // ⚠️ [수정됨] moodIndex 대신 emotion을 사용!
              chartSpots.add(
                  FlSpot(i.toDouble(), _getMoodScore(entries.first.emotion)));
            }
          }
          final xLength = _chartDateRange.duration.inDays.toDouble();

          return SingleChildScrollView(
            child: Column(
              children: [
                // -------------------------------------------------------
                // 📅 1. 캘린더 위젯
                // -------------------------------------------------------
                TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  // 이모티콘 마커 표시
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, date, events) {
                      if (events.isNotEmpty) {
                        final entry = events.first as DiaryEntry;
                        return Positioned(
                          right: 1, bottom: 1,
                          // ⚠️ [수정됨] moodIndex 대신 emotion 사용!
                          child: Text(_getMoodEmoji(entry.emotion),
                              style: const TextStyle(fontSize: 12)),
                        );
                      }
                      return null;
                    },
                  ),
                  calendarStyle: const CalendarStyle(
                    todayDecoration: BoxDecoration(
                        color: Color(0xFF2E7D32), shape: BoxShape.circle),
                    selectedDecoration: BoxDecoration(
                        color: Color(0xFF81C784), shape: BoxShape.circle),
                    defaultTextStyle: TextStyle(color: Colors.white),
                    weekendTextStyle: TextStyle(color: Colors.redAccent),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });

                    // 작성 페이지로 이동
                    final events = _getEventsForDay(selectedDay);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DiaryWriteScreen(
                          selectedDate: selectedDay,
                          existingEntry:
                              events.isNotEmpty ? events.first : null,
                        ),
                      ),
                    );
                  },
                  onPageChanged: (focusedDay) => _focusedDay = focusedDay,
                  eventLoader: _getEventsForDay,
                ),

                const SizedBox(height: 30),

                // -------------------------------------------------------
                // 📊 2. 그래프 영역
                // -------------------------------------------------------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("기분 흐름",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      InkWell(
                        onTap: _pickDateRange,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color:
                                    const Color(0xFF81C784).withOpacity(0.5)),
                          ),
                          child: Text(
                            "${DateFormat('MM.dd').format(_chartDateRange.start)} ~ ${DateFormat('MM.dd').format(_chartDateRange.end)}",
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  height: 200,
                  padding: const EdgeInsets.only(right: 20, left: 10),
                  child: chartSpots.isEmpty
                      ? const Center(
                          child: Text("기록된 기분이 없어요 텅~",
                              style: TextStyle(color: Colors.grey)))
                      : LineChart(
                          LineChartData(
                            minX: 0,
                            maxX: xLength,
                            minY: 0,
                            maxY: 6,
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: xLength > 10 ? xLength / 5 : 1,
                                  getTitlesWidget: (value, meta) {
                                    int index = value.toInt();
                                    if (index >= 0 && index <= xLength) {
                                      final date = _chartDateRange.start
                                          .add(Duration(days: index));
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                            DateFormat('M/d').format(date),
                                            style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 10)),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  reservedSize: 30,
                                  getTitlesWidget: (value, meta) {
                                    String text = '';
                                    switch (value.toInt()) {
                                      case 5:
                                        text = '🥰';
                                        break; // Happy
                                      case 3:
                                        text = '😐';
                                        break; // Neutral
                                      case 2:
                                        text = '😴';
                                        break; // Tired
                                      case 1:
                                        text = '😭';
                                        break; // Sad/Angry
                                    }
                                    return Text(text,
                                        style: const TextStyle(fontSize: 14));
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: chartSpots,
                                isCurved: true,
                                color: const Color(0xFF81C784),
                                barWidth: 4,
                                isStrokeCapRound: true,
                                dotData: FlDotData(show: true),
                                belowBarData: BarAreaData(
                                    show: true,
                                    color: const Color(0xFF81C784)
                                        .withOpacity(0.2)),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),

      // 글쓰기 버튼
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_selectedDay != null) {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        DiaryWriteScreen(selectedDate: _selectedDay!)));
          }
        },
        child: const Icon(Icons.edit),
      ),
    );
  }
}
