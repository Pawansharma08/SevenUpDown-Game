import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(SevenUpDownApp());
}

class SevenUpDownApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '7 Up 7 Down',
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Roboto',
      ),
      home: GameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  int dice1 = 1;
  int dice2 = 1;
  int totalScore = 0;
  int balance = 1000; // Starting balance
  int currentBet = 0;
  String selectedBet = '';
  bool isRolling = false;
  String gameResult = '';
  Color resultColor = Colors.black;
  List<String> gameHistory = [];

  late AnimationController _diceController;
  late Animation<double> _diceAnimation;

  final Random random = Random();
  final TextEditingController betController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _diceController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _diceAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _diceController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _diceController.dispose();
    betController.dispose();
    super.dispose();
  }

  void rollDice() {
    if (selectedBet.isEmpty || currentBet <= 0 || currentBet > balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a valid bet and amount!')),
      );
      return;
    }

    setState(() {
      isRolling = true;
      gameResult = '';
    });

    _diceController.forward().then((_) {
      setState(() {
        dice1 = random.nextInt(6) + 1;
        dice2 = random.nextInt(6) + 1;
        totalScore = dice1 + dice2;
        isRolling = false;

        // Determine win/loss
        bool won = false;
        if (selectedBet == '7 Down' && totalScore < 7) won = true;
        if (selectedBet == '7 Up' && totalScore > 7) won = true;
        if (selectedBet == '7 Lucky' && totalScore == 7) won = true;

        if (won) {
          int winAmount = selectedBet == '7 Lucky' ? currentBet * 4 : currentBet * 2;
          balance += winAmount;
          gameResult = 'You Won! +${winAmount}';
          resultColor = Colors.green;
        } else {
          balance -= currentBet;
          gameResult = 'You Lost! -${currentBet}';
          resultColor = Colors.red;
        }

        // Add to history
        gameHistory.insert(0,
            'Dice: $dice1 + $dice2 = $totalScore | Bet: $selectedBet | ${won ? "Won" : "Lost"} ${won ? "+" : "-"}${won ? (selectedBet == '7 Lucky' ? currentBet * 4 : currentBet * 2) : currentBet}'
        );
        if (gameHistory.length > 10) {
          gameHistory.removeLast();
        }

        // Reset bet
        currentBet = 0;
        selectedBet = '';
        betController.clear();
      });
      _diceController.reset();
    });
  }

  Widget buildDice(int value) {
    return AnimatedBuilder(
      animation: _diceAnimation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _diceAnimation.value * 4 * 3.14159,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: Center(
              child: buildDiceDots(value),
            ),
          ),
        );
      },
    );
  }

  Widget buildDiceDots(int value) {
    return GridView.count(
      crossAxisCount: 3,
      padding: EdgeInsets.all(8),
      children: List.generate(9, (index) {
        bool showDot = false;
        switch (value) {
          case 1:
            showDot = index == 4;
            break;
          case 2:
            showDot = index == 0 || index == 8;
            break;
          case 3:
            showDot = index == 0 || index == 4 || index == 8;
            break;
          case 4:
            showDot = index == 0 || index == 2 || index == 6 || index == 8;
            break;
          case 5:
            showDot = index == 0 || index == 2 || index == 4 || index == 6 || index == 8;
            break;
          case 6:
            showDot = index == 0 || index == 2 || index == 3 || index == 5 || index == 6 || index == 8;
            break;
        }
        return Container(
          margin: EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: showDot ? Colors.black : Colors.transparent,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Widget buildBetButton(String betType, Color color) {
    bool isSelected = selectedBet == betType;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedBet = betType;
          });
        },
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4),
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.white : Colors.grey.shade400,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                betType,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 4),
              Text(
                betType == '7 Lucky' ? '1:4' : '1:2',
                style: TextStyle(
                  color: isSelected ? Colors.white70 : Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text('7 Up 7 Down', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.green.shade600,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Balance Card
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Colors.green.shade600, Colors.green.shade800],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Text('Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    SizedBox(height: 8),
                    Text('₹$balance', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Dice Area
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text('Roll the Dice!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        buildDice(dice1),
                        Icon(Icons.add, size: 24, color: Colors.grey.shade600),
                        buildDice(dice2),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Total: $totalScore',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green.shade800),
                      ),
                    ),
                    if (gameResult.isNotEmpty) ...[
                      SizedBox(height: 12),
                      Text(
                        gameResult,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: resultColor),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Betting Section
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Place Your Bet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                    SizedBox(height: 16),

                    // Bet Type Selection
                    Row(
                      children: [
                        buildBetButton('7 Down', Colors.red.shade600),
                        buildBetButton('7 Lucky', Colors.orange.shade600),
                        buildBetButton('7 Up', Colors.blue.shade600),
                      ],
                    ),

                    SizedBox(height: 20),

                    // Bet Amount Input
                    TextField(
                      controller: betController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Bet Amount',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixText: '₹',
                        suffixIcon: Icon(Icons.monetization_on),
                      ),
                      onChanged: (value) {
                        setState(() {
                          currentBet = int.tryParse(value) ?? 0;
                        });
                      },
                    ),

                    SizedBox(height: 20),

                    // Quick Bet Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [50, 100, 250, 500].map((amount) {
                        return GestureDetector(
                          onTap: () {
                            betController.text = amount.toString();
                            setState(() {
                              currentBet = amount;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.green.shade300),
                            ),
                            child: Text('₹$amount', style: TextStyle(color: Colors.green.shade800)),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Roll Button
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isRolling ? null : rollDice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 8,
                ),
                child: isRolling
                    ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    SizedBox(width: 12),
                    Text('Rolling...', style: TextStyle(fontSize: 18, color: Colors.white)),
                  ],
                )
                    : Text('ROLL DICE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),

            SizedBox(height: 24),

            // Game History
            if (gameHistory.isNotEmpty) ...[
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Game History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                      SizedBox(height: 12),
                      ...gameHistory.take(5).map((history) {
                        bool isWin = history.contains('Won');
                        return Container(
                          margin: EdgeInsets.only(bottom: 8),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isWin ? Colors.green.shade50 : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: isWin ? Colors.green.shade200 : Colors.red.shade200),
                          ),
                          child: Text(
                            history,
                            style: TextStyle(
                              fontSize: 12,
                              color: isWin ? Colors.green.shade800 : Colors.red.shade800,
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ],

            SizedBox(height: 24),

            // Game Rules
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Game Rules', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                    SizedBox(height: 12),
                    Text('🎲 7 Down: Sum < 7 (Payout 1:2)', style: TextStyle(fontSize: 14)),
                    Text('🍀 7 Lucky: Sum = 7 (Payout 1:4)', style: TextStyle(fontSize: 14)),
                    Text('🎯 7 Up: Sum > 7 (Payout 1:2)', style: TextStyle(fontSize: 14)),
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