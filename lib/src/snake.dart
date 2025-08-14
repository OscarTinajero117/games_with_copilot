import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class Snake extends StatelessWidget {
  const Snake({super.key});

  @override
  Widget build(BuildContext context) {
    return const SnakeGame();
  }
}

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

enum Direction { up, down, left, right }

class _SnakeGameState extends State<SnakeGame> {
  static const int rows = 20;
  static const int columns = 20;
  static const int squareSize = 20;

  List<Point<int>> snake = [Point(10, 10)];
  Point<int> food = Point(5, 5);
  Direction direction = Direction.right;
  Timer? timer;
  int score = 0;
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();
    startGame();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startGame() {
    timer?.cancel(); // Cancelar cualquier timer existente
    timer = Timer.periodic(Duration(milliseconds: 200), (Timer t) {
      if (mounted) {
        // Verificar que el widget aún esté montado
        setState(() {
          moveSnake();
          checkCollision();
        });
      }
    });
  }

  void moveSnake() {
    final head = snake.first;
    Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
        break;
    }

    snake.insert(0, newHead);

    if (newHead == food) {
      score += 10;
      generateFood();
    } else {
      snake.removeLast();
    }
  }

  void generateFood() {
    final random = Random();
    Point<int> newFood;

    do {
      newFood = Point(random.nextInt(columns), random.nextInt(rows));
    } while (snake.contains(newFood));

    food = newFood;
  }

  void checkCollision() {
    final head = snake.first;

    // Colisión con bordes
    if (head.x < 0 || head.x >= columns || head.y < 0 || head.y >= rows) {
      endGame();
    }

    // Colisión consigo misma
    for (int i = 1; i < snake.length; i++) {
      if (snake[i] == head) {
        endGame();
      }
    }
  }

  void endGame() {
    timer?.cancel();
    isGameOver = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('¡Game Over!'),
        content: Text('Tu puntuación: $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetGame();
            },
            child: Text('Reiniciar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Regresar al menú
            },
            child: Text('Menú'),
          ),
        ],
      ),
    );
  }

  void resetGame() {
    timer?.cancel(); // Asegurarse de cancelar el timer anterior
    setState(() {
      snake = [Point(10, 10)];
      food = Point(5, 5);
      direction = Direction.right;
      score = 0;
      isGameOver = false;
    });
    startGame(); // Iniciar el juego fuera del setState
  }

  void changeDirection(Direction newDirection) {
    // Evita que la serpiente se mueva en dirección opuesta inmediata
    if ((direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up) ||
        (direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left)) {
      return;
    }
    direction = newDirection;
  }

  Widget buildBoard() {
    return Container(
      width: columns * squareSize.toDouble(),
      height: rows * squareSize.toDouble(),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7), // Transparencia para ver el fondo
        border: Border.all(color: Colors.grey.withOpacity(0.8), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // Dibuja la serpiente
          for (var point in snake)
            Positioned(
              left: point.x * squareSize.toDouble(),
              top: point.y * squareSize.toDouble(),
              child: Container(
                width: squareSize.toDouble(),
                height: squareSize.toDouble(),
                decoration: BoxDecoration(
                  color: Colors.green[400],
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 2,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
          // Dibuja la comida con imagen
          Positioned(
            left: food.x * squareSize.toDouble(),
            top: food.y * squareSize.toDouble(),
            child: Container(
              width: squareSize.toDouble(),
              height: squareSize.toDouble(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(squareSize / 2),
                border: Border.all(color: Colors.yellow[300]!, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.yellow.withOpacity(0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(squareSize / 2),
                child: Image.asset(
                  'assets/free-virus.png',
                  width: squareSize.toDouble(),
                  height: squareSize.toDouble(),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback si la imagen no existe
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildControls() {
    return Column(
      children: [
        IconButton(
          iconSize: 36,
          icon: Icon(Icons.keyboard_arrow_up, color: Colors.white),
          onPressed: () => changeDirection(Direction.up),
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[800],
            foregroundColor: Colors.white,
          ),
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 36,
              icon: Icon(Icons.keyboard_arrow_left, color: Colors.white),
              onPressed: () => changeDirection(Direction.left),
              style: IconButton.styleFrom(
                backgroundColor: Colors.grey[800],
                foregroundColor: Colors.white,
              ),
            ),
            SizedBox(width: 40),
            IconButton(
              iconSize: 36,
              icon: Icon(Icons.keyboard_arrow_right, color: Colors.white),
              onPressed: () => changeDirection(Direction.right),
              style: IconButton.styleFrom(
                backgroundColor: Colors.grey[800],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        IconButton(
          iconSize: 36,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.white),
          onPressed: () => changeDirection(Direction.down),
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[800],
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/fondo.jpeg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.3), // Oscurecer un poco el fondo
              BlendMode.darken,
            ),
            onError: (error, stackTrace) {
              // Fallback si la imagen no existe
            },
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(
              'Snake Game',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.black.withOpacity(0.7),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            elevation: 0,
          ),
          body: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Puntuación: $score',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 20),
                buildBoard(),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: buildControls(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
