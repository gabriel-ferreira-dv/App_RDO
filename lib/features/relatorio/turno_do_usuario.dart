import '../auth/auth_service.dart';
import '../auth/models/usuario.dart';
import 'turno_noturno.dart';

class TurnoDoUsuario {
  const TurnoDoUsuario(this._auth, this._turnoNoturno);

  final AuthService _auth;
  final TurnoNoturnoService _turnoNoturno;

  // A matrícula que vale: a do perfil renovado no servidor, ou a guardada.
  String matriculaDe(Usuario usuario) =>
      _auth.usuarioLogado?.matricula ?? usuario.matricula;

  bool ehNoturno(Usuario usuario) =>
      _turnoNoturno.ehNoturno(matriculaDe(usuario));

  // O "hoje" de trabalho do usuário (o turno é lido a cada uso).
  RelogioDoTurno relogioDe(Usuario usuario) =>
      RelogioDoTurno(noturno: () => ehNoturno(usuario));
}
