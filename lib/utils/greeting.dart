class Greeting {
  static String getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return "Pagi 🌞";
    } else if (hour >= 12 && hour < 15) {
      return "Siang ☀️";
    } else if (hour >= 15 && hour < 18) {
      return "Sore 🌇";
    } else {
      return "Malam 🌙";
    }
  }
}
