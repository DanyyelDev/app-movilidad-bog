// Textos de la interfaz (guía 4.3: español de Colombia, tuteo, frases cortas).
// Los textos compartidos viven aquí; cada módulo agrupa los suyos al inicio de
// su archivo. Para traducir la app basta con reemplazar estas clases.

class S {
  S._();

  // --- Generales -------------------------------------------------------------
  static const next = 'Siguiente';
  static const skip = 'Saltar';
  static const skipStep = 'Omitir';
  static const close = 'Cerrar';
  static const cancel = 'Cancelar';
  static const save = 'Guardar';
  static const saved = 'Guardado';
  static const share = 'Compartir';
  static const retry = 'Reintentar';
  static const loading = 'Cargando…';
  static const free = 'Gratis';
  static const notNow = 'Ahora no';
  static const allow = 'Permitir';
  static const enter = 'Entrar';
  static const letsGo = 'Vamos';
  static const example = 'Dato de ejemplo';
  static const seeAll = 'Ver todo';
  static const howToGet = 'Cómo llegar';
  static const undo = 'Deshacer';
  static const done = 'Listo';
  static const send = 'Enviar';
  static const simulated = 'Función simulada en la muestra';
  static String pageOf(int a, int b) => 'Página $a de $b';
  static String stepOf(int a, int b) => 'Paso $a de $b';
  static String updated(String date) => 'Actualizado: $date';
  static String sourceLine(String label, String date) => 'Fuente: $label · $date';

  // --- Navegación --------------------------------------------------------------
  static const tabCompare = 'Comparar';
  static const tabNews = 'Actualidad';
  static const tabCommunity = 'Comunidad';
  static const tabPrudencia = 'Prudencia';
  static const tabProfile = 'Perfil';
  static const andenActive = 'Estás en El Andén · Toca para ver el museo';

  // --- Estados -----------------------------------------------------------------
  static String offline(String date) => 'Sin conexión. Mostramos lo último guardado ($date).';
  static String offlinePending(int n) => n == 1 ? ' 1 acción se enviará al volver.' : ' $n acciones se enviarán al volver.';
  static const errorGeneric = 'No pudimos cargar esto. Revisa tu conexión e intenta de nuevo.';
  static const permissionDenied = 'Sin permiso de ubicación usamos el centro de tu localidad. Puedes activarlo en Ajustes.';
  static const routeSaved = 'Ruta guardada';
  static const routeRemoved = 'Ruta quitada de guardados';

  // --- Accesibilidad -------------------------------------------------------------
  static String benefitsA11y(int money, int people, int air) =>
      'Beneficios: ahorro nivel $money de 3, bienestar nivel $people de 3, aire nivel $air de 3';
  static String mapA11y(int lines, int pins) => 'Mapa con $lines trazados y $pins puntos';
  static const splashA11y = 'Prudencia se enciende';
  static const institutionalA11y = 'Alcaldía Mayor de Bogotá, Secretaría Distrital de Movilidad';
  static const doneA11y = 'Prudencia celebra';

  // --- Institucional -----------------------------------------------------------
  static const sdmShort = 'Secretaría de\nMovilidad';
  static const bogota = 'BOGOTÁ';
  static String sdmChannel(String phone) => 'No tengo ese dato oficial. Puedes consultar la línea de la Secretaría de Movilidad: $phone.';

  // --- Invitado ------------------------------------------------------------------
  static const guestTitle = 'Crea tu cuenta para guardar esto';
  static const guestText = 'Es gratis y toma un minuto. Al terminar vuelves justo aquí.';
  static const createAccount = 'Crear cuenta';
  static const enterAsGuest = 'Entrar como invitado';
  static const haveAccount = 'Ya tengo cuenta';

  // --- Bienvenida ------------------------------------------------------------------
  static const welcome1Title = 'Bogotá es tu escenario';
  static const welcome1Text = 'Cada viaje cuenta. Descubre otras formas de moverte por la ciudad.';
  static const welcome2Title = 'Compara antes de salir';
  static const welcome2Text = 'Tiempo, dinero y aire para cada opción. Tú decides.';
  static const welcome3Title = 'Tu personaje avanza contigo';
  static const welcome3Text = 'Crea tu avatar, suma días a tu racha y desbloquea fondos de Bogotá.';
  static const levelUpExample = 'Ciclista de la cuadra';

  // --- Ingreso (simulado) --------------------------------------------------------------
  static const methodTitle = '¿Cómo quieres crear tu cuenta?';
  static const loginTitle = '¿Cómo quieres entrar?';
  static const methodText = 'Solo pedimos lo necesario. Nunca publicamos tu nombre real.';
  static const withGoogle = 'Continuar con Google';
  static const withApple = 'Continuar con Apple';
  static const withMicrosoft = 'Continuar con Microsoft';
  static const withEmail = 'Continuar con correo';
  static const authSimulated = 'Muestra: el ingreso está simulado y no se conecta a ningún servicio.';
  static String simulatedLogin(String p) => 'Ingreso con $p simulado';
  static const emailTitle = '¿Cuál es tu correo?';
  static const email = 'Correo electrónico';
  static const emailInvalid = 'Revisa el correo: falta la @ o el dominio.';
  static const passwordTitle = 'Crea una contraseña';
  static const passwordLoginTitle = 'Escribe tu contraseña';
  static const password = 'Contraseña';
  static const showPassword = 'Mostrar contraseña';
  static const hidePassword = 'Ocultar contraseña';
  static const ruleLength = 'Mínimo 8 caracteres';
  static const ruleNumber = 'Al menos un número';
  static const forgotPassword = 'Olvidé mi contraseña';
  static const forgotSimulated = 'Te enviamos un enlace (simulado) a tu correo.';

  // --- Registro ---------------------------------------------------------------------------
  static const aliasTitle = '¿Cómo quieres que te llamemos?';
  static const aliasPrudencia = 'Es tu apodo público. No uses tu nombre completo.';
  static const alias = 'Apodo';
  static const aliasTaken = 'Ese apodo ya está en uso. Prueba con otro.';
  static const localityTitle = '¿En qué localidad vives?';
  static const localityPrudencia = 'Así te muestro avisos de tu zona. Nunca pedimos tu dirección.';
  static const searchLocality = 'Buscar localidad';
  static const preferNotSay = 'Prefiero no decir';
  static const modesTitle = '¿Cómo te mueves normalmente?';
  static const modesPrudencia = 'Puedes elegir varios. Sin juicios: también vale el carro.';
  static const archetypeTitle = '¿Con cuál te identificas?';
  static const archetypePrudencia = 'Es opcional. Me ayuda a darte mejores consejos.';
  static const archetypes = [
    'Quiero ahorrar',
    'Me importa el aire',
    'Quiero hacer ejercicio',
    'Busco llegar rápido',
    'Viajo con niños',
    'Quiero cambiar de carro',
  ];
  static const consentTitle = 'Tus datos, tus reglas';
  static const consentPrudencia = 'Léelo con calma. Puedes cambiar todo después en Ajustes.';
  static const consentSummary = [
    'Usamos tu ubicación solo mientras usas la app, y solo si la activas.',
    'Tus recorridos publicados ocultan el inicio y el final.',
    'Nunca vendemos tus datos.',
    'Puedes descargar o borrar tus datos cuando quieras.',
  ];
  static const readPolicy = 'Leer la política completa';
  static const consentCheck = 'Acepto el tratamiento de mis datos según la política (Ley 1581 de 2012).';
  static const acceptAndContinue = 'Aceptar y continuar';
  static const policyVersion = '0.3-borrador';
  static const policyTitle = 'Política de tratamiento de datos';
  static const policyDraft = 'Borrador de la muestra. El texto final lo redacta la oficina jurídica de la SDM.';
  static const policyBody = [
    'Responsable: Secretaría Distrital de Movilidad de Bogotá.',
    'Finalidad: comparar opciones de viaje, mostrar tu progreso y, si lo autorizas, publicar recorridos con el inicio y el final ocultos.',
    'Datos: apodo, localidad, modos frecuentes, viajes registrados y, si lo activas, ubicación aproximada.',
    'Derechos: conocer, actualizar, rectificar y suprimir tus datos, y revocar la autorización desde Ajustes > Mis datos.',
    'Guardamos la versión de esta política, la fecha y una huella del texto que aceptaste.',
  ];
  static const permissionsTitle = 'Dos permisos opcionales';
  static const permissionsPrudencia = 'Si dices que no, la app sigue funcionando.';
  static const permLocation = 'Ubicación';
  static const permLocationWhy = 'Para sugerir rutas desde donde estás. Solo mientras usas la app.';
  static const permNotifications = 'Notificaciones';
  static const permNotificationsWhy = 'Máximo una al día: avisos de tu zona y de tu racha.';
  static const permissionGranted = 'Permitido';
  static const permissionsLater = 'Puedes cambiar esto cuando quieras en Ajustes.';
  static String doneTitle(String name) => '¡Listo, $name!';
  static const doneText = 'Ya puedes comparar tu primer viaje.';

  // --- Prudencia ----------------------------------------------------------------------------
  static const prudencia = 'Prudencia';
  static const askPrudencia = 'Preguntar a Prudencia';
  static String prudenciaHello(String name) => 'Hola, $name';
  static const prudenciaIntro = 'Soy Prudencia, la guía de movilidad de la Secretaría. Te respondo con datos y te digo de dónde salen.';
  static String prudenciaContext(String label) => 'Hablando de: $label';
  static const prudenciaSuggestions = [
    '¿Hoy tengo pico y placa?',
    '¿Cómo llego a El Andén?',
    '¿Me conviene comprar carro?',
    '¿Cómo está el aire hoy?',
  ];
  static const prudenciaThinking = 'Prudencia está pensando…';
  static const prudenciaHint = 'Escribe tu pregunta';
  static const voiceTooltip = 'Hablar con Prudencia';
  static const voiceSoon = 'La voz está simulada en la muestra: escribe tu pregunta.';
  static const wasUseful = '¿Te sirvió?';
  static const useful = 'Sí, me sirvió';
  static const notUseful = 'No me sirvió';
}
