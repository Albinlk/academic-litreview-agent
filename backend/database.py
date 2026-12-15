import os
import socket
from contextlib import contextmanager
from typing import Any, Iterable
from urllib.parse import urlparse

try:
    import psycopg2
    from psycopg2 import Error as DatabaseError
    from psycopg2.extras import RealDictCursor
    from psycopg2.pool import SimpleConnectionPool

    _PSYCOPG_VERSION = 2
except ModuleNotFoundError:
    import psycopg
    from psycopg import Error as DatabaseError
    from psycopg.rows import dict_row

    SimpleConnectionPool = None
    RealDictCursor = None
    _PSYCOPG_VERSION = 3


DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://postgres@localhost:5432/academic_research_agent",
)
CONNECT_TIMEOUT_SECONDS = int(os.getenv("DATABASE_CONNECT_TIMEOUT_SECONDS", "5"))

_pool: Any | None = None


class DatabaseUnavailableError(RuntimeError):
    pass


def _get_pool() -> Any:
    global _pool
    if _pool is None:
        if _PSYCOPG_VERSION == 3:
            return None
        _assert_database_port_open()
        _pool = SimpleConnectionPool(
            minconn=1,
            maxconn=10,
            dsn=DATABASE_URL,
            connect_timeout=CONNECT_TIMEOUT_SECONDS,
        )
    return _pool


@contextmanager
def get_connection():
    _assert_database_port_open()
    pool = _get_pool()
    conn = (
        psycopg.connect(
            DATABASE_URL,
            row_factory=dict_row,
            connect_timeout=CONNECT_TIMEOUT_SECONDS,
        )
        if _PSYCOPG_VERSION == 3
        else pool.getconn()
    )
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        if _PSYCOPG_VERSION == 3:
            conn.close()
        else:
            pool.putconn(conn)


def fetch_one(query: str, params: Iterable[Any] | None = None) -> dict[str, Any] | None:
    with get_connection() as conn:
        cursor_args = {"cursor_factory": RealDictCursor} if _PSYCOPG_VERSION == 2 else {}
        with conn.cursor(**cursor_args) as cursor:
            cursor.execute(query, params)
            row = cursor.fetchone()
            return dict(row) if row else None


def fetch_all(query: str, params: Iterable[Any] | None = None) -> list[dict[str, Any]]:
    with get_connection() as conn:
        cursor_args = {"cursor_factory": RealDictCursor} if _PSYCOPG_VERSION == 2 else {}
        with conn.cursor(**cursor_args) as cursor:
            cursor.execute(query, params)
            return [dict(row) for row in cursor.fetchall()]


def execute(query: str, params: Iterable[Any] | None = None) -> None:
    with get_connection() as conn:
        with conn.cursor() as cursor:
            cursor.execute(query, params)


def run_migration_file(path: str) -> None:
    with open(path, "r", encoding="utf-8") as migration:
        sql = migration.read()
    execute(sql)


def _assert_database_port_open() -> None:
    parsed = urlparse(DATABASE_URL)
    host = parsed.hostname
    port = parsed.port or 5432
    if not host:
        return
    try:
        with socket.create_connection((host, port), timeout=CONNECT_TIMEOUT_SECONDS):
            return
    except OSError as exc:
        raise DatabaseUnavailableError(
            f"Could not connect to PostgreSQL at {host}:{port}"
        ) from exc
