import json
from datetime import datetime, timedelta
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import unquote, urlparse

TOKEN = "jwt-token-demo-iupb-2026"

MONEDAS = [
    {"id": 1, "moneda": "Yuan chino", "sigla": "CNY", "simbolo": "¥", "emisor": "China"},
    {"id": 2, "moneda": "Dólar estadounidense", "sigla": "USD", "simbolo": "$", "emisor": "Estados Unidos"},
    {"id": 3, "moneda": "Euro", "sigla": "EUR", "simbolo": "€", "emisor": "Unión Europea"},
    {"id": 4, "moneda": "Peso colombiano", "sigla": "COP", "simbolo": "$", "emisor": "Colombia"},
]

CAMBIOS_YUAN_EJEMPLO = {
    "2024-12-31": 7.2992700729927,
    "2025-01-01": 7.2992700729927,
    "2025-01-02": 7.29980290532156,
    "2025-01-03": 7.31047591198187,
    "2025-01-04": 7.31047591198187,
    "2025-01-05": 7.31047591198187,
    "2025-01-06": 7.32976618045884,
}

VALORES_BASE = {
    1: 7.3150,
    2: 1.0,
    3: 0.9625,
    4: 4380.50,
}


class ApiMonedasHandler(BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization, Accept")

    def _json(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self._cors()
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _autorizado(self):
        return self.headers.get("Authorization") == f"Bearer {TOKEN}"

    def do_OPTIONS(self):
        self.send_response(204)
        self._cors()
        self.end_headers()

    def do_GET(self):
        path = urlparse(self.path).path

        if path.startswith("/api/usuarios/validar/"):
            partes = [unquote(p) for p in path.split("/") if p]
            if len(partes) == 5 and partes[3] == "admin" and partes[4] == "1234":
                self._json(200, {"usuario": partes[3], "token": TOKEN})
                return
            self._json(401, {"error": "Usuario o clave incorrectos"})
            return

        if path == "/api/monedas/listar":
            if not self._autorizado():
                self._json(401, {"error": "Token inválido o faltante"})
                return
            self._json(200, MONEDAS)
            return

        self._json(404, {"error": "Endpoint no encontrado"})

    def do_POST(self):
        path = urlparse(self.path).path

        if path == "/api/monedas/listarporperiodo":
            if not self._autorizado():
                self._json(401, {"error": "Token inválido o faltante"})
                return

            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            data = json.loads(raw)

            id_moneda = int(data.get("idMoneda", 1))
            desde_str = data.get("desde", "2025-01-01")
            hasta_str = data.get("hasta", "2025-01-31")

            try:
                inicio = datetime.strptime(desde_str, "%Y-%m-%d")
                fin = datetime.strptime(hasta_str, "%Y-%m-%d")
            except ValueError:
                self._json(400, {"error": "Use el formato YYYY-MM-DD"})
                return

            base = VALORES_BASE.get(id_moneda, 1.0)
            cambios = []
            actual = inicio
            dia = 0
            while actual <= fin and dia < 90:
                fecha_str = actual.strftime("%Y-%m-%d")
                if id_moneda == 1 and fecha_str in CAMBIOS_YUAN_EJEMPLO:
                    valor = CAMBIOS_YUAN_EJEMPLO[fecha_str]
                else:
                    valor = round(base + ((dia % 5) * 0.004215), 14)
                cambios.append({"fecha": fecha_str, "valor": valor})
                actual += timedelta(days=1)
                dia += 1

            self._json(200, cambios)
            return

        self._json(404, {"error": "Endpoint no encontrado"})


if __name__ == "__main__":
    server = HTTPServer(("0.0.0.0", 8080), ApiMonedasHandler)
    print("API activa en http://localhost:8080")
    print("Login -> Usuario: admin | Clave: 1234")
    server.serve_forever()