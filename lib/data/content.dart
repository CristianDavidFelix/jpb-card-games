import 'dart:math';

/// Intensidad del contenido que elige el grupo en Ajustes.
enum Intensity {
  suave('Suave', 'Para romper el hielo'),
  picante('Picante', 'Vergonzoso y de farra'),
  sinFiltro('Sin filtro', 'Sexoso, solo para valientes +18');

  const Intensity(this.label, this.description);
  final String label;
  final String description;
}

class Content {
  Content._();

  static const _yoNuncaSuave = [
    'he fingido estar enfermo para no ir al trabajo o a clases',
    'me he quedado dormido en un bus y me he pasado de parada',
    'he stalkeado a mi ex en redes',
    'he mentido sobre mi edad',
    'he llorado viendo una película animada',
    'me he caído en público y he fingido que no pasó nada',
    'he enviado un mensaje a la persona equivocada',
    'he hablado mal de alguien que está en esta mesa',
    'he usado la ropa de otra persona sin pedirla',
    'he cantado en la ducha a todo pulmón',
    'me he comido algo que se cayó al piso',
    'he dejado a alguien en visto a propósito',
    'he copiado en un examen',
    'he roto algo y he culpado a otra persona',
    'he fingido que me sé una canción en el karaoke',
    'me he perdido en un centro comercial',
    'he regalado algo que me regalaron',
    'he dicho "ya estoy llegando" sin salir de la casa',
    'he hablado solo en la calle',
    'he pedido comida a domicilio dos veces el mismo día',
    'he usado el wifi del vecino',
    'he olvidado el cumpleaños de mi mejor amigo',
    'he fingido que no vi a alguien para no saludar',
    'me he tomado una selfie en el baño',
    'he dormido más de 14 horas seguidas',
    'he comido un encebollado para curar el chuchaqui',
    'he fingido tener señal mala para colgar una llamada',
    'me he equivocado de nombre al saludar a alguien',
    'he visto una serie completa en un solo día',
    'he dicho que leí un libro sin haberlo leído',
  ];

  static const _yoNuncaPicante = [
    'he vomitado en una farra',
    'me he despertado sin saber cómo llegué a mi casa',
    'he llamado borracho a mi ex',
    'me he dado un beso con alguien de este grupo',
    'he tomado Zhumir puro hasta no acordarme de nada',
    'he bailado encima de una mesa',
    'me han botado de una discoteca',
    'he mentido para salir de farra',
    'he tenido un crush con la pareja de un amigo',
    'he coqueteado para que me inviten un trago',
    'he borrado fotos de una farra al día siguiente',
    'me he quedado dormido en una fiesta',
    'he ido a trabajar o a clases con chuchaqui',
    'he tenido una cita a ciegas',
    'he usado una app de citas',
    'he dado un beso a alguien cuyo nombre no sabía',
    'he terminado con alguien por mensaje',
    'he revisado el celular de mi pareja',
    'me he enamorado de un profesor o profesora',
    'he salido con dos personas al mismo tiempo',
    'he enviado un audio borracho del que me arrepiento',
    'he regresado con un ex',
    'he hecho el ridículo frente a mi crush',
    'he tomado cerveza al desayuno',
    'he ido a una fiesta sin que me inviten',
    'he besado a alguien en la primera cita',
    'me he escapado de la casa para ir a una farra',
    'he tenido un crush con alguien de esta mesa',
    'he publicado algo borracho en redes',
    'he ghosteado a alguien',
  ];

  static const _yoNuncaSinFiltro = [
    'he tenido sexo en un carro',
    'he enviado un nude',
    'he tenido un encuentro de una noche',
    'he tenido sexo en un lugar público',
    'he fingido un orgasmo',
    'me han descubierto mis papás en algo íntimo',
    'he tenido sexo con alguien que conocí ese mismo día',
    'he hecho un trío',
    'he tenido sexo en la casa de mis papás',
    'he usado juguetes sexuales',
    'he tenido sexo con un ex después de terminar',
    'he besado a alguien de mi mismo sexo',
    'he tenido sexo en la playa',
    'he tenido sexo en el trabajo',
    'he hecho sexting',
    'he tenido sexo en la primera cita',
    'he tenido una fantasía con alguien de esta mesa',
    'he estado con dos personas de la misma familia',
    'he tenido sexo en un motel',
    'he grabado un video íntimo',
    'he tenido sexo en un baño de discoteca',
    'he tenido algo con un compañero de trabajo',
    'he sido infiel',
    'me han sido infiel y lo supe por otra persona',
    'he tenido un amigo con derechos',
    'he hecho strip tease',
    'he tenido sexo borracho del que no me acuerdo bien',
    'me he acostado con alguien solo por despecho',
  ];

  /// Barquito: "Mi barquito viene cargado de… cosas con la letra X".
  static const _barquitoLetters = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'L',
    'M',
    'N',
    'P',
    'R',
    'S',
    'T',
    'V',
  ];

  /// Cultura chupística: cada uno dice algo de la categoría.
  static const _culturaSuave = [
    'Marcas de cerveza',
    'Marcas de licor',
    'Cócteles',
    'Equipos de fútbol ecuatorianos',
    'Provincias del Ecuador',
    'Platos típicos ecuatorianos',
    'Reguetoneros',
    'Marcas de carros',
    'Países de Sudamérica',
    'Frutas',
    'Series de Netflix',
    'Superhéroes',
    'Futbolistas ecuatorianos',
    'Capitales del mundo',
    'Marcas de ropa',
    'Canciones de farra',
    'Snacks de tienda',
    'Apps del celular',
    'Animales de Galápagos',
    'Cantantes ecuatorianos',
    'Discotecas o bares conocidos',
    'Excusas para no ir a trabajar',
  ];

  static const _culturaPicante = [
    'Formas de decir "borracho"',
    'Malas palabras ecuatorianas',
    'Cosas que se dicen en el chuchaqui',
    'Lugares donde has dado un beso',
    'Excusas para no contestar a tu ex',
    'Cosas que no le dirías a tu suegra',
    'Posiciones del Kamasutra',
    'Apodos cariñosos de pareja',
    'Lugares raros para hacerlo',
  ];

  static List<String> yoNuncaPool(Intensity i) => [
        ..._yoNuncaSuave,
        if (i != Intensity.suave) ..._yoNuncaPicante,
        if (i == Intensity.sinFiltro) ..._yoNuncaSinFiltro,
      ];

  static List<String> culturaPool(Intensity i) => [
        ..._culturaSuave,
        if (i != Intensity.suave)
          ..._culturaPicante
              .where((c) => i == Intensity.sinFiltro || !c.contains('Kama')),
      ];

  static String randomLetter(Random rng) =>
      _barquitoLetters[rng.nextInt(_barquitoLetters.length)];
}

/// Entrega elementos al azar sin repetir hasta agotar la lista.
class ShuffleBag<T> {
  ShuffleBag(this._source, this._rng);
  final List<T> _source;
  final Random _rng;
  final List<T> _bag = [];

  T next() {
    if (_bag.isEmpty) {
      _bag.addAll(_source);
      _bag.shuffle(_rng);
    }
    return _bag.removeLast();
  }
}
