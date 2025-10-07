import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'bird.dart';
import 'my_profile_link.dart';
import 'barriers.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {

  static double birdYaxis = 0;
  double time = 0;
  double height = 0;
  double initialHeight = birdYaxis;

  static double barrierXone = 2;
  static double barrierXtwo = barrierXone + 1.5;

  double barrierOneTopHeight = 150;
  double barrierOneBottomHeight = 150;
  double barrierTwoTopHeight = 200;
  double barrierTwoBottomHeight = 120;

  int score = 0;
  int bestScore = 0;
  bool gameHasStarted = false;

  final Random rng = Random();

  void jump() {
    setState(() {
      time = 0;
      initialHeight = birdYaxis;
    });
  }

  void startGame() {
    gameHasStarted = true;
    Timer.periodic(const Duration(milliseconds: 60), (timer) {
      time += 0.05;
      height = -4.9 * time * time + 2.8 * time;
      setState(() {
        birdYaxis = initialHeight - height;
      });

      // move barriers
      setState(() {
        if (barrierXone < -2) {
          barrierXone += 3.5;
        } else {
          barrierXone -= 0.05;
        }
        if (barrierXtwo < -2) {
          barrierXtwo += 3.5;
        } else {
          barrierXtwo -= 0.05;
        }
      });

      // check collisions
      if (checkCollision()) {
        timer.cancel();
        gameHasStarted = false;
      }

      // scoring system
      checkScore();
    });
  }

  void randomizeBarrierHeights(int barrierNumber) {
    double minHeight = 100;
    double maxHeight = 250;
    double gap = 180;

    double topHeight =
        minHeight + rng.nextInt((maxHeight - minHeight).toInt());
    double bottomHeight = 400 - topHeight - gap;

    if (barrierNumber == 1) {
      barrierOneTopHeight = topHeight;
      barrierOneBottomHeight = bottomHeight;
    } else {
      barrierTwoTopHeight = topHeight;
      barrierTwoBottomHeight = bottomHeight;
    }
  }

  bool checkCollision() {
    // --- barrier 1 ---
    if (barrierXone < 0.1 && barrierXone > -0.5) {
      double gapTop = -barrierOneTopHeight / 250;
      double gapBottom = barrierOneBottomHeight / 250;

      // strict collision: any part touching barrier
      if (birdYaxis <= gapTop || birdYaxis >= gapBottom) {
        _showGameOverDialog();
        return true;
      }
    }

    // --- barrier 2 ---
    if (barrierXtwo < 0.1 && barrierXtwo > -0.5) {
      double gapTop = -barrierTwoTopHeight / 250;
      double gapBottom = barrierTwoBottomHeight / 250;

      if (birdYaxis <= gapTop || birdYaxis >= gapBottom) {
        _showGameOverDialog();
        return true;
      }
    }

    // ground collision
    if (birdYaxis > 1) {
      _showGameOverDialog();
      return true;
    }

    return false;
  }


  void checkScore() {
    if (barrierXone < -0.2 && barrierXone > -0.3) score++;
    if (barrierXtwo < -0.2 && barrierXtwo > -0.3) score++;
  }

  void resetGame() {
    Navigator.pop(context);
    setState(() {
      birdYaxis = 0;
      time = 0;
      initialHeight = birdYaxis;
      barrierXone = 2;
      barrierXtwo = barrierXone + 1.5;
      score = 0;
      gameHasStarted = false;
    });
  }

  void _showGameOverDialog() {
    if (score > bestScore) bestScore = score;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            "Game Over",
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Barriers Skipped: $score"),
              Text("Score: $score"),
              Text("Best: $bestScore"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: resetGame,
              child: const Text("Play Again"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        //MusicManager.playBackgroundMusic();
        if (gameHasStarted) {
          jump();
        } else {
          startGame();
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: Stack(
                children: [
                  Container(
                    height: double.infinity,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/sentiet_logo_nobg.png',
                    ),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(0, birdYaxis),
                    duration: const Duration(milliseconds: 0),
                    child: const MyBird(),
                  ),
                  Container(
                    alignment: const Alignment(0, -0.3),
                    child: gameHasStarted
                        ? const Text(" ")
                        : const Text(
                      "TAP TO PLAY",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // barrier 1
                  AnimatedContainer(
                    alignment: Alignment(barrierXone, 1.1),
                    duration: const Duration(milliseconds: 0),
                    child: MyBarrier(size: barrierOneBottomHeight),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(barrierXone, -1.1),
                    duration: const Duration(milliseconds: 0),
                    child: MyBarrier(size: barrierOneTopHeight),
                  ),
                  // barrier 2
                  AnimatedContainer(
                    alignment: Alignment(barrierXtwo, 1.1),
                    duration: const Duration(milliseconds: 0),
                    child: MyBarrier(size: barrierTwoBottomHeight),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(barrierXtwo, -1.1),
                    duration: const Duration(milliseconds: 0),
                    child: MyBarrier(size: barrierTwoTopHeight),
                  ),
                ],
              ),
            ),
            Container(height: 15, color: Colors.green),
            Expanded(
              child: Container(
                color: Color(0xFFFD688E),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "SCORE",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "$score",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "BEST",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "$bestScore",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 80.0, bottom: 20),
                child: Row(
                  children: [
                    Text('Built By ',style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500), ),
                    MyProfileLink()
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

