import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';

void main() {
  runApp(const Clocks());
}

class Clocks extends StatefulWidget {
  const Clocks({super.key});

  @override
  State<Clocks> createState() => _MyAppState();
}

class _MyAppState extends State<Clocks> {
  Timer? _timer; //Can contain null
  /*
  OR
  use late Timer _timer;
  just means creating a timer later on
*/
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    //Set initial time
    _currentTime = DateTime.now();
    //Update time every second
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  // dispose() is called when widget/ state is being removed
  void dispose() {
    // If timer is not null, call cancel() method
    _timer?.cancel(); //Avoid resource leaks.
    super.dispose();
  }

  @override
  /* Use a stack to layer the clock hands on top
of the clock face*/
  Widget build(BuildContext context) {
    /*Core logic: convert current hours, minutes,
  seconds into angles in radians*/
    // 360 degrees in 60 sec
    double secondAngle = (_currentTime.second / 60) * 2 * math.pi;
    // 360 degrees in 60 min
    double minuteAngle = (_currentTime.minute / 60) * 2 * math.pi;
    // Hour hand moves slightly as minutes passes
    // Hour in 12 hour format + fraction of the current hour
    double hourAngle =
        ((_currentTime.hour % 12 + _currentTime.minute / 60) /
        12 *
        2 *
        math.pi);

    return Center(
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),

        child: Stack(
          alignment: Alignment.center,
          children: [
            _buildHand(
              angle: hourAngle,
              width: 6,
              height: 80,
              color: Colors.black,
              alignment: Alignment(0, -0.5),
            ),
            _buildHand(
              angle: minuteAngle,
              width: 4,
              height: 110,
              color: Colors.grey[700]!,
              alignment: Alignment(0, -0.6),
            ),
            _buildHand(
              angle: secondAngle,
              width: 2,
              height: 130,
              color: Colors.red,
              alignment: Alignment(0, -0.7),
            ),

            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHand({
    required double angle,
    required double width,
    required double height,
    required Color color,
    required Alignment alignment,
  }) {
    return Transform.rotate(
      angle: angle,
      child: Align(
        alignment: alignment,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(width / 2), // Make it rounded
          ),
        ),
      ),
    );
  }

  Widget showHour(double hourAngle) {
    return Transform.rotate(
      angle: hourAngle,

      child: Align(
        alignment: Alignment(0, -0.5),

        child: Container(
          width: 6,

          height: 80,

          decoration: BoxDecoration(
            color: Colors.black,

            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget showMinute(double minuteAngle) {
    return Transform.rotate(
      angle: minuteAngle,

      child: Align(
        alignment: Alignment(0, -0.6),

        child: Container(
          width: 4,

          height: 110,

          decoration: BoxDecoration(
            color: Colors.grey[700],

            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget showSecond(double secondAngle) {
    return Transform.rotate(
      angle: secondAngle,

      child: Align(
        alignment: Alignment(0, -0.7),

        child: Container(
          width: 2,
          height: 130,

          decoration: BoxDecoration(
            color: Colors.red,

            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }
}



/*
Timer? is slightly safer. In a complex app, it's possible for a widget to be created and then disposed 
of so quickly that initState() never finishes (or an error happens). In that extremely rare case, late
 would crash the app (because dispose would be called before _timer was initialized), but Timer? would 
 handle it gracefully (_timer would still be null, and _timer?.cancel() would safely do nothing).
*/

/*
1. Timer? _timer; --> you used Timer? (nullable) correctly because you told the compiler how to handle 
   the null case.

2. DateTime? _currentTime; --> declare _currentTime as nullable, the compiler throws errors in 
   your build method because double secondAngle = (_currentTime.second / 60) * 2 * math.pi; so,
   The compiler stops you and says: "Whoa! You told me _currentTime could be null, but now you're 
   using the regular dot (.) to access .second! What am I supposed to do if it's null? I can't 
   get .second from null! This is unsafe."

3. You didn't use the ?. operator. You used the . operator, which is a forceful command that 
   assumes the object is not null.

4. We can use the "Bang" operator (!) to tell the compiler, "I know better than you." 
   You would have to "bang" every single use
   double secondAngle = (_currentTime!.second / 60) * 2 * math.pi;
   OR
   Use the late keyword 
*/

