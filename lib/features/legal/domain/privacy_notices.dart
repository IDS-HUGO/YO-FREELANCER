// ============================================================================
// YO-FREELANCER — AVISOS DE PRIVACIDAD OFICIALES (LFPDPPP MÉXICO)
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// Todos los derechos reservados.
// ============================================================================

class PrivacyClause {
  final String number;
  final String title;
  final String body;

  const PrivacyClause({
    required this.number,
    required this.title,
    required this.body,
  });
}

class PrivacyNotices {
  PrivacyNotices._();

  static const String version = '2026.12-v2';
  static const String responsibleEntity =
      'YO FREELANCER MÉXICO (Titular: Hugo Francisco Luis)';
  static const String contactEmail = 'privacidad@yofreelancer.com';
  static const String supportEmail = 'soporte@yofreelancer.com';

  /// Texto íntegro unificado del Aviso de Privacidad Integral conforme a la
  /// Ley Federal de Protección de Datos Personales en Posesión de los Particulares (LFPDPPP).
  static const List<PrivacyClause> integralClauses = [
    PrivacyClause(
      number: 'I',
      title: 'Identidad y Domicilio del Responsable',
      body:
          'YO FREELANCER MÉXICO (operada por su titular Hugo Francisco Luis), con domicilio '
          'convencional para oír y recibir notificaciones en los Estados Unidos Mexicanos y '
          'correo electrónico de contacto privacidad@yofreelancer.com, es el Responsable del '
          'uso, tratamiento y protección de sus datos personales, en estricto apego a la Ley '
          'Federal de Protección de Datos Personales en Posesión de los Particulares (LFPDPPP), '
          'su Reglamento y los Lineamientos del Aviso de Privacidad vigentes en México.',
    ),
    PrivacyClause(
      number: 'II',
      title: 'Datos Personales Recabados',
      body:
          'Para operar la plataforma en modalidad dual (Cliente y Proveedor "YOER"), recabamos '
          'las siguientes categorías de datos:\n'
          '• Datos de identificación y perfil público: Nombre completo, nombre de usuario (@usuario), '
          'fotografía de perfil, biografía, oficio o especialidad, calificaciones y reseñas de trabajos.\n'
          '• Datos de contacto (encriptados): Correo electrónico y número telefónico (cifrado extremo a extremo '
          'y enmascarado en pantalla para evitar fraudes fuera de la plataforma).\n'
          '• Datos de geolocalización precisa (GPS): Coordenadas de latitud y longitud, municipio, colonia y '
          'domicilio donde se solicita o ejecuta una tarea presencial, así como ubicación para filtrar el Radar '
          'Municipal en el rango de kilómetros elegido por el usuario.\n'
          '• Datos financieros y transaccionales: Tokenización segura de medios de pago mediante Stripe (nunca '
          'almacenamos CVV ni números completos de tarjeta), historial de reservas en garantía (Escrow), '
          'movimientos en YOER Cash y datos fiscales (RFC) cuando aplique.\n'
          '• Actividad en Red Social interna ("YoFans"): Lista de seguidores (YoFans), cuentas seguidas, '
          'publicaciones de portafolio/trabajos, reacciones y comentarios públicos dentro de la app.',
    ),
    PrivacyClause(
      number: 'III',
      title: 'Datos Biométricos y Verificación de Identidad (KYC sin Almacenamiento)',
      body:
          'Con el único propósito de prevenir suplantación de identidad, fraudes y proteger la integridad '
          'física de Clientes y YOERs en servicios presenciales, solicitamos por única ocasión la captura '
          'de su identificación oficial vigente (INE o Pasaporte) y una fotografía facial en tiempo real (selfie) '
          'con prueba de vida (liveness detection).\n\n'
          'GARANTÍA DE CERO RETENCIÓN BIOMÉTRICA: Las imágenes capturadas se procesan exclusivamente en '
          'memoria volátil (RAM) dentro de nuestro microservicio aislado de verificación y SE DESTRUYEN DE '
          'INMEDIATO en milisegundos tras calcular el resultado matemático de coincidencia. YO FREELANCER '
          'NO almacena, guarda ni crea bases de datos con fotografías de su rostro ni de su credencial.',
    ),
    PrivacyClause(
      number: 'IV',
      title: 'Finalidades Primarias del Tratamiento (Necesarias para el Servicio)',
      body:
          'Sus datos personales se utilizan para:\n'
          '1. Crear, autenticar y administrar su cuenta dual (Cliente / YOER).\n'
          '2. Mostrar y filtrar tareas y servicios cercanos dentro del rango geográfico municipal seleccionado '
          'en el Radar GPS, evitando mostrar solicitudes fuera de su zona operativa.\n'
          '3. Compartir la dirección y horario exacto de un servicio ÚNICAMENTE entre el Cliente contratante '
          'y el YOER asignado/confirmado.\n'
          '4. Custodiar pagos en garantía (Escrow), liberar fondos al YOER al completarse el trabajo y retener '
          'la comisión tecnológica del 10%.\n'
          '5. Impedir conflictos de interés y autocontrataciones (validar que el creador de una tarea o servicio '
          'no se postule ni contrate a sí mismo).\n'
          '6. Habilitar el perfil social, conteo de YoFans, publicaciones de trabajos y sistema bilateral de '
          'calificaciones y reputación verificada.\n'
          '7. Atender aclaraciones, disputas, reportes de seguridad, amonestaciones y requerimientos legales.',
    ),
    PrivacyClause(
      number: 'V',
      title: 'Finalidades Secundarias (Opcionales)',
      body:
          'De manera adicional, podremos utilizar sus datos de forma disociada y estadística para:\n'
          '• Mostrar servicios destacados relevantes mediante "Yoer Ads" identificados con la etiqueta "Patrocinado".\n'
          '• Enviar notificaciones de eventos comunitarios, voluntariados e insignias desbloqueadas.\n'
          'Si no desea que sus datos sean tratados para finalidades secundarias, puede manifestarlo en cualquier '
          'momento escribiendo a privacidad@yofreelancer.com sin que ello afecte su uso de la plataforma.',
    ),
    PrivacyClause(
      number: 'VI',
      title: 'Transferencia de Datos Personales',
      body:
          'YO FREELANCER NO vende, alquila ni comercializa sus datos personales a terceros. Únicamente se '
          'realizan remisiones técnicas cifradas (TLS 1.3 / AES-256) a encargados de infraestructura '
          'indispensables para prestar el servicio:\n'
          '• Stripe, Inc.: Procesamiento certificado PCI-DSS Nivel 1 de pagos con tarjeta y custodia Escrow.\n'
          '• Supabase, Inc.: Alojamiento seguro de base de datos con políticas de seguridad a nivel de fila (RLS).\n'
          '• Autoridades competentes y SAT: Únicamente cuando exista mandato legal fundado y motivado o '
          'cumplimiento de obligaciones fiscales aplicables a plataformas digitales en México.',
    ),
    PrivacyClause(
      number: 'VII',
      title: 'Medios para Ejercer Derechos ARCO y Revocar el Consentimiento',
      body:
          'Usted tiene derecho a conocer qué datos personales tenemos de usted, para qué los utilizamos y las '
          'condiciones del uso que les damos (Acceso); solicitar la corrección de su información (Rectificación); '
          'que la eliminemos de nuestros registros cuando considere que no se está utilizando adecuadamente '
          '(Cancelación); así como oponerse al uso de sus datos para fines específicos (Oposición).\n\n'
          'Procedimiento ARCO: Envíe una solicitud al correo privacidad@yofreelancer.com o desde Ajustes > Ayuda '
          'indicando: (1) Nombre completo y correo registrado, (2) Descripción clara de los datos sobre los que '
          'busca ejercer sus derechos ARCO o revocar su consentimiento, y (3) Documento que acredite su identidad. '
          'Recibirá respuesta vinculante en un plazo máximo de 20 días hábiles conforme al artículo 32 de la LFPDPPP.',
    ),
    PrivacyClause(
      number: 'VIII',
      title: 'Permisos del Dispositivo Móvil y Cambios al Aviso de Privacidad',
      body:
          'La aplicación solicita permisos de Ubicación (GPS) únicamente mientras usted usa la app para situar '
          'tareas en su municipio/rango del Radar o registrar el domicilio de un servicio, así como Cámara/Galería '
          'para subir evidencias, publicaciones o verificar su identidad. Usted puede desactivar estos permisos '
          'desde los ajustes de su teléfono en cualquier momento.\n\n'
          'Cualquier modificación sustancial al presente Aviso de Privacidad será notificada dentro de la '
          'aplicación móvil y en nuestro portal oficial, solicitando nuevamente su confirmación expresa.',
    ),
  ];

  static String summaryForScope(PrivacyScope scope) {
    switch (scope) {
      case PrivacyScope.general:
        return 'Al crear tu cuenta o usar YO FREELANCER, tus datos de perfil, contacto cifrado, '
            'actividad social (YoFans) y reputación son protegidos bajo la LFPDPPP. No vendemos tu '
            'información a terceros y puedes ejercer tus derechos ARCO en privacidad@yofreelancer.com.';
      case PrivacyScope.serviceContract:
        return 'AVISO DE PRIVACIDAD PARA SERVICIOS Y RESERVAS:\n\n'
            '• Tu nombre y la dirección exacta indicada para el servicio se compartirán ÚNICAMENTE con '
            'el YOER o Cliente involucrado en esta contratación.\n'
            '• Tu pago queda protegido en garantía (Escrow) mediante Stripe PCI-DSS y solo se libera al '
            'concluir satisfactoriamente el trabajo (reteniendo el 10% de comisión de plataforma).\n'
            '• Por seguridad, tu número telefónico permanece cifrado y oculto; toda coordinación se '
            'resguarda dentro de YO FREELANCER.';
      case PrivacyScope.geolocation:
        return 'AVISO DE PRIVACIDAD DE GEOLOCALIZACIÓN Y RADAR GPS:\n\n'
            '• Utilizaremos la ubicación GPS actual de tu dispositivo exclusivamente para posicionar tu '
            'solicitud o mostrarte tareas reales dentro del radio de kilómetros de tu municipio.\n'
            '• NO rastreamos tu ubicación en segundo plano cuando cierras la app.\n'
            '• Otros usuarios en el Radar solo ven la distancia aproximada en kilómetros hasta que aceptes '
            'o asignes formalmente la tarea.';
      case PrivacyScope.socialPost:
        return 'AVISO DE PRIVACIDAD DE PERFIL SOCIAL Y YOFANS:\n\n'
            '• Las publicaciones, fotografías de trabajos realizados, comentarios y calificaciones que '
            'compartas serán visibles para la comunidad y tus seguidores ("YoFans").\n'
            '• Evita incluir en fotos públicas datos sensibles, domicilios exactos de terceros, placas '
            'vehiculares o números telefónicos personales.';
      case PrivacyScope.biometricKyc:
        return 'AVISO DE PRIVACIDAD BIOMÉTRICO (CERO ALMACENAMIENTO):\n\n'
            '• Las fotografías de tu identificación oficial y selfie se procesan en memoria RAM efímera '
            'únicamente para validar tu identidad y evitar cuentas falsas.\n'
            '• Las imágenes se eliminan de inmediato tras la validación y jamás se guardan en disco ni se '
            'comparten con terceros.';
    }
  }
}

enum PrivacyScope {
  general,
  serviceContract,
  geolocation,
  socialPost,
  biometricKyc,
}
