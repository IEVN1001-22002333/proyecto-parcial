from datetime import date, datetime
from flask.json.provider import DefaultJSONProvider


class JsonProvider(DefaultJSONProvider):
    @staticmethod
    def default(valor):
        if isinstance(valor, datetime):
            return valor.replace(microsecond=0).isoformat()
        if isinstance(valor, date):
            return valor.isoformat()
        return DefaultJSONProvider.default(valor)
