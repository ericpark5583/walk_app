import 'package:flutter/material.dart';

void main() {
  runApp(const LuckWalkApp());
}

class LuckWalkApp extends StatelessWidget {
  const LuckWalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LuckWalk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF108981),
          secondary: Color(0xFFF59E0B),
        ),
      ),
      home: const MainHomeScreen(),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  // 앱 상태 변수
  int totalPoints = 1250;
  int pendingPoints = 150;
  int currentSteps = 7842;
  int goalSteps = 10000;
  int tickets = 12;

  // 1. 일반 포인트 수령
  void _claimPoints() {
    if (pendingPoints <= 0) return;
    setState(() {
      totalPoints += pendingPoints;
      pendingPoints = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('포인트 수령 완료!'), duration: Duration(seconds: 1)),
    );
  }

  // 2. 3배 보상 광고 모달 팝업
  void _claimTriplePointsWithAd() {
    if (pendingPoints <= 0) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('🎬 보상형 광고 시청 중...', style: TextStyle(color: Colors.white)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFF59E0B)),
            SizedBox(height: 16),
            Text('3배 포인트를 적립하고 있습니다.', style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                totalPoints += (pendingPoints * 3);
                pendingPoints = 0;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🎬 광고 시청 완료! 3배 포인트가 적립되었습니다.'),
                  backgroundColor: Color(0xFF108981),
                ),
              );
            },
            child: const Text('광고 건너뛰기/완료', style: TextStyle(color: Color(0xFFF59E0B))),
          )
        ],
      ),
    );
  }

  // 3. 응모권 구매 (100pt 차감)
  void _buyTicket() {
    if (totalPoints < 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('포인트가 부족합니다. (최소 100 pt 필요)')),
      );
      return;
    }

    setState(() {
      totalPoints -= 100;
      tickets += 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🎟️ \$50 아마존 추첨 응모권 1장을 구매했습니다!')),
    );
  }

  // 4. 걸음 수 및 대기 포인트 테스트 증가
  void _simulateWalk() {
    setState(() {
      currentSteps += 350;
      pendingPoints += 25;
    });
  }

  @override
  Widget build(BuildContext context) {
    double progress = (currentSteps / goalSteps).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'LuckWalk',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars, color: Color(0xFFF59E0B), size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Eric ($totalPoints pt)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // 1. 아바타 캐릭터 영역
            GestureDetector(
              onTap: _simulateWalk,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF108981), width: 1.5),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.directions_walk, size: 60, color: Color(0xFF108981)),
                    SizedBox(height: 8),
                    Text(
                      '[ My Avatar ]',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '⚡ 캐릭터 터치시 +350 걸음 테스트',
                      style: TextStyle(color: Color(0xFFF59E0B), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 2. 걸음 수 현황
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('Today Steps', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 5),
                  Text(
                    '$currentSteps',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF108981),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.black26,
                      color: const Color(0xFF108981),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Goal: $goalSteps (${(progress * 100).toInt()}% 달성)',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. 포인트 수령 / 3X 부스터 버튼
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    '쌓인 포인트: $pendingPoints pt',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: pendingPoints > 0 ? _claimPoints : null,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.grey),
                          ),
                          child: Text(
                            '그냥 받기\n($pendingPoints pt)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: pendingPoints > 0 ? _claimTriplePointsWithAd : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            '🎬 3배 받기\n(${pendingPoints * 3} pt)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. $50 아마존 추첨 카드
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF108981), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF108981)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        r"Today's $50 Amazon Draw",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Icon(Icons.card_giftcard, color: Color(0xFFF59E0B)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '남은 시간: 02시간 15분',
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      Text(
                        '내 응모권: $tickets장',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFF59E0B),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _buyTicket,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF108981),
                      ),
                      child: const Text(
                        '100pt로 응모권 1장 구매',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}