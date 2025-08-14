import 'package:flutter/material.dart';

class TicTacToe extends StatefulWidget {
  const TicTacToe({super.key});

  @override
  _TicTacToeState createState() => _TicTacToeState();
}

enum Player { X, O, None }

class _TicTacToeState extends State<TicTacToe> {
  // Estado del tablero: lista de 9 casillas
  late List<Player> _board;
  // Puntuaciones de jugadores
  int _scoreX = 0;
  int _scoreO = 0;
  // Jugador que tiene el turno
  late Player _currentTurn;
  // Partidas jugadas para detectar empate
  late int _movesMade;
  // Para rastrear si el juego ha terminado
  bool _gameEnded = false;

  @override
  void initState() {
    super.initState();
    _resetBoard();
    _scoreX = 0;
    _scoreO = 0;
  }

  /// Reinicia solo el tablero, sin tocar la puntuación
  void _resetBoard() {
    setState(() {
      _board = List<Player>.filled(9, Player.None);
      _movesMade = 0;
      _currentTurn = Player.X;
      _gameEnded = false;
    });
  }

  /// Reinicia tablero y puntuaciones
  void _resetGame() {
    setState(() {
      _scoreX = 0;
      _scoreO = 0;
      _resetBoard();
    });
  }

  /// Maneja la pulsación de una casilla
  void _handleTap(int index) {
    if (_board[index] != Player.None || _gameEnded) {
      return; // celda ocupada o juego terminado
    }

    setState(() {
      _board[index] = _currentTurn;
      _movesMade++;

      if (_checkWinner(_currentTurn)) {
        // Asigna punto y muestra diálogo de victoria
        _gameEnded = true;
        if (_currentTurn == Player.X) {
          _scoreX++;
        } else {
          _scoreO++;
        }
        // Delay para mostrar el último movimiento antes del diálogo
        Future.delayed(Duration(milliseconds: 300), () {
          if (mounted) {
            _showEndDialog('🎉 ${_playerSymbol(_currentTurn)} gana! 🎉');
          }
        });
      } else if (_movesMade == 9) {
        // Empate
        _gameEnded = true;
        Future.delayed(Duration(milliseconds: 300), () {
          if (mounted) {
            _showEndDialog('🤝 ¡Empate! 🤝');
          }
        });
      } else {
        // Cambia turno
        _currentTurn = _currentTurn == Player.X ? Player.O : Player.X;
      }
    });
  }

  /// Comprueba si el jugador actual ha ganado
  bool _checkWinner(Player p) {
    // Todas las combinaciones ganadoras
    List<List<int>> wins = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // filas
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // columnas
      [0, 4, 8], [2, 4, 6], // diagonales
    ];
    for (var combo in wins) {
      if (_board[combo[0]] == p &&
          _board[combo[1]] == p &&
          _board[combo[2]] == p) {
        return true;
      }
    }
    return false;
  }

  /// Muestra un diálogo al finalizar la partida
  void _showEndDialog(String title) {
    showDialog(
      context: context,
      barrierDismissible: false, // obliga a elegir opción
      builder: (context) => AlertDialog(
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Puntuación Final:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text('Jugador X', style: TextStyle(fontSize: 14)),
                    Text(
                      '$_scoreX',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text('Jugador O', style: TextStyle(fontSize: 14)),
                    Text(
                      '$_scoreO',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text('Nueva Partida', style: TextStyle(fontSize: 16)),
            onPressed: () {
              Navigator.of(context).pop();
              _resetBoard();
            },
          ),
          TextButton(
            child: Text('Salir al Menú', style: TextStyle(fontSize: 16)),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Regresar al menú principal
            },
          ),
        ],
      ),
    );
  }

  /// Muestra un diálogo de pausa
  void _showPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('⏸️ Juego en Pausa'),
        content: Text('¿Qué quieres hacer?'),
        actions: [
          TextButton(
            child: Text('Continuar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text('Nueva Partida'),
            onPressed: () {
              Navigator.of(context).pop();
              _resetBoard();
            },
          ),
          TextButton(
            child: Text('Reiniciar Puntuación'),
            onPressed: () {
              Navigator.of(context).pop();
              _resetGame();
            },
          ),
          TextButton(
            child: Text('Salir al Menú'),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Regresar al menú principal
            },
          ),
        ],
      ),
    );
  }

  /// Convierte enum Player a símbolo de texto
  String _playerSymbol(Player p) {
    switch (p) {
      case Player.X:
        return 'X';
      case Player.O:
        return 'O';
      default:
        return '';
    }
  }

  /// Obtiene el color del jugador
  Color _playerColor(Player p) {
    switch (p) {
      case Player.X:
        return Colors.blue;
      case Player.O:
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'Tic Tac Toe',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.pause, color: Colors.white),
            onPressed: _showPauseDialog,
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _resetBoard,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Indicador de puntuación mejorado
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Jugador X',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$_scoreX',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'VS',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          'Jugador O',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$_scoreO',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Indicador de turno mejorado
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: _gameEnded
                      ? Colors.grey[300]
                      : _playerColor(_currentTurn),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _gameEnded ? Icons.stop : Icons.play_arrow,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      _gameEnded
                          ? 'Juego Terminado'
                          : 'Turno: ${_playerSymbol(_currentTurn)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              // Tablero 3x3 mejorado
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: SizedBox(
                  width: 300,
                  height: 300,
                  child: GridView.builder(
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _handleTap(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _board[index] == Player.None
                                ? Colors.grey[100]
                                : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _board[index] == Player.None
                                  ? Colors.grey[300]!
                                  : _playerColor(_board[index]),
                              width: 2,
                            ),
                            boxShadow: _board[index] != Player.None
                                ? [
                                    BoxShadow(
                                      color: _playerColor(
                                        _board[index],
                                      ).withOpacity(0.3),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              _playerSymbol(_board[index]),
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: _playerColor(_board[index]),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(height: 30),

              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _resetBoard,
                    icon: Icon(Icons.refresh),
                    label: Text('Nueva Partida'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _resetGame,
                    icon: Icon(Icons.restart_alt),
                    label: Text('Reiniciar Todo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
