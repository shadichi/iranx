class TimerController {
  String minutesDisplayString(int remainingSeconds) {
    var minutes = (remainingSeconds ~/ 60);

    return '${minutes == 0
        ? '00'
        : minutes < 10
        ? '0$minutes'
        : minutes}';
  }

  String secondsDisplayString(int remainingSeconds) {
    var minutes = (remainingSeconds ~/ 60);
    var seconds = remainingSeconds - (minutes * 60);

    return '${seconds == 0
        ? '00'
        : seconds < 10
        ? '0$seconds'
        : seconds}';
  }
}
