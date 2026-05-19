abstract class SplashState {}

class SplashInitial extends SplashState {}

class SplashNavigate extends SplashState {
  SplashNavigate(this.destination);
  final String destination;
}
