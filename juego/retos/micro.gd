class_name Micro
## El micrófono del navegador. Solo mide cuánto ruido hay: no graba ni envía nada.

const ABRIR := """
(() => {
	if (window.scaryMicro) return;
	const m = window.scaryMicro = { estado: 'pidiendo', nivel: 0, tope: 0.06, suelo: 0.002, fuerza: 0, grita: false, susurra: false, golpes: 0, cuando: 0 };
	m.hace = () => (performance.now() - m.cuando) / 1000;
	navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: true, noiseSuppression: false, autoGainControl: false } }).then(voz => {
		const c = new AudioContext(), a = c.createAnalyser(), TROZO = 512;
		a.fftSize = 16384;
		const d = new Float32Array(a.fftSize);
		c.createMediaStreamSource(voz).connect(a);
		m.estado = 'listo';
		let antes = c.currentTime, valle = 0, calma = 0;
		// Repasa todo lo oído desde la última vez, a trocitos: aunque el juego vaya a tirones no se pierde nada.
		setInterval(() => {
			if (c.state === 'suspended') c.resume();
			const trozos = Math.min(d.length / TROZO, Math.floor((c.currentTime - antes) * c.sampleRate / TROZO));
			if (trozos < 1) return;
			antes = trozos * TROZO < d.length ? antes + trozos * TROZO / c.sampleRate : c.currentTime;
			a.getFloatTimeDomainData(d);
			for (let k = trozos; k > 0; k--) {
				let s = 0;
				for (let i = d.length - k * TROZO, fin = i + TROZO; i < fin; i++) s += d[i] * d[i];
				m.nivel = Math.max(Math.sqrt(s / TROZO), m.nivel * 0.9);
				// Cada micrófono oye distinto: se compara con la voz más fuerte oída y con el ruido de fondo.
				m.tope = Math.max(0.06, m.nivel, m.tope * 0.99985);
				m.suelo = Math.min(m.nivel, m.suelo * 1.0015 + 5e-7);
				m.fuerza = m.nivel > Math.max(0.004, m.suelo * 2.2) ? m.nivel / m.tope : 0;
				m.grita = m.fuerza > 0.45;
				m.susurra = m.fuerza > 0 && (m.fuerza < 0.4 || m.nivel < 0.045);
				if (--calma > 0) valle = m.fuerza;
				else if (m.fuerza > valle + 0.2) {
					calma = 11;
					m.golpes++;
					m.cuando = performance.now() - k * TROZO / c.sampleRate * 1000;
				}
				valle = Math.min(valle, m.fuerza);
			}
		}, 25);
	}).catch(() => { m.estado = 'no'; setTimeout(() => { delete window.scaryMicro; }, 500); });
})()
"""

static var _objeto: JavaScriptObject
static var _golpes := 0


static func hay() -> bool:
	return OS.has_feature("web") and bool(JavaScriptBridge.eval("!!(navigator.mediaDevices && navigator.mediaDevices.getUserMedia)", true))


## Hay que llamarlo desde un clic o una tecla: el navegador pregunta si se permite.
static func pedir() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(ABRIR, true)
		_objeto = JavaScriptBridge.get_interface("scaryMicro")


## Lo encendí otro día: al entrar en la casa se vuelve a pedir, o no oiría nada.
static func recordar() -> void:
	if Ajustes.leer("microfono") and not listo() and hay():
		pedir()


static func negado() -> bool:
	return _objeto != null and str(_objeto.estado) == "no"


static func listo() -> bool:
	return Ajustes.leer("microfono") and _objeto != null and str(_objeto.estado) == "listo"


## De 0 a 1: lo fuerte que suena ahora, comparado con lo más fuerte que se ha oído.
static func fuerza() -> float:
	return clampf(float(_objeto.fuerza), 0.0, 1.0) if listo() else 0.0


static func grita() -> bool:
	return listo() and bool(_objeto.grita)


## Cuántos segundos hace que empezó el último golpe de voz, como un «croac».
## Solo lo dice una vez por golpe; si no hay ninguno nuevo, -1.
static func golpe() -> float:
	if not listo() or int(_objeto.golpes) == _golpes:
		return -1.0
	_golpes = int(_objeto.golpes)
	return float(_objeto.hace())


static func susurra() -> bool:
	return listo() and bool(_objeto.susurra)
