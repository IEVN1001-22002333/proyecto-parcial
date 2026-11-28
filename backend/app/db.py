import contextvars
from contextlib import contextmanager

import mysql.connector
from app.config import Config

_transaccion_actual = contextvars.ContextVar("transaccion_actual", default=None)


def get_connection():
    return mysql.connector.connect(
        host=Config.DB_HOST,
        port=Config.DB_PORT,
        user=Config.DB_USER,
        password=Config.DB_PASSWORD,
        database=Config.DB_NAME,
    )


@contextmanager
def transaccion():
    """Agrupa todas las consultas del bloque en una sola transacción.

    Si el bloque termina bien se confirma todo; si lanza una excepción se
    revierte todo. Si ya hay una transacción abierta, se une a ella.
    """
    if _transaccion_actual.get() is not None:
        yield
        return
    conn = get_connection()
    token = _transaccion_actual.set(conn)
    try:
        conn.start_transaction()
        yield
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        _transaccion_actual.reset(token)
        conn.close()


def _conexion():
    conn = _transaccion_actual.get()
    if conn is not None:
        return conn, False
    return get_connection(), True


def fetch_all(sql, params=()):
    conn, propia = _conexion()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(sql, params)
        return cursor.fetchall()
    finally:
        cursor.close()
        if propia:
            conn.close()


def fetch_one(sql, params=()):
    conn, propia = _conexion()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(sql, params)
        return cursor.fetchone()
    finally:
        cursor.close()
        if propia:
            conn.close()


def execute(sql, params=()):
    conn, propia = _conexion()
    cursor = conn.cursor()
    try:
        cursor.execute(sql, params)
        if propia:
            conn.commit()
        return cursor.lastrowid
    finally:
        cursor.close()
        if propia:
            conn.close()


def execute_filas(sql, params=()):
    """Igual que execute, pero devuelve cuántas filas cambió la sentencia."""
    conn, propia = _conexion()
    cursor = conn.cursor()
    try:
        cursor.execute(sql, params)
        if propia:
            conn.commit()
        return cursor.rowcount
    finally:
        cursor.close()
        if propia:
            conn.close()
