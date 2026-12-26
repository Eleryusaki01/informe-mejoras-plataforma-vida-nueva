-- Tablas agregadas a la base de datos de la plataforma escolar
-- para la asignacion de tests de QuizDock y el modo tarea asincrono.

CREATE TABLE IF NOT EXISTS juegos_asignaciones (
    id serial PRIMARY KEY,
    quiz_id text NOT NULL,
    quiz_titulo text NOT NULL DEFAULT '',
    host_qd_id text NOT NULL,
    docente_id integer NOT NULL,
    curso_id integer NOT NULL,
    materia_id integer NOT NULL,
    activo boolean NOT NULL DEFAULT true,
    asignado_en timestamptz NOT NULL DEFAULT now(),
    cierra_en timestamptz,
    UNIQUE (quiz_id, curso_id, materia_id)
);

ALTER TABLE juegos_asignaciones
    ADD COLUMN IF NOT EXISTS cierra_en timestamptz;

CREATE TABLE IF NOT EXISTS juegos_intentos (
    id serial PRIMARY KEY,
    asignacion_id integer NOT NULL REFERENCES juegos_asignaciones(id) ON DELETE CASCADE,
    quiz_id text NOT NULL,
    estudiante_id integer NOT NULL,
    respuestas jsonb NOT NULL DEFAULT '{}'::jsonb,
    correctas integer NOT NULL DEFAULT 0,
    total integer NOT NULL DEFAULT 0,
    iniciado_en timestamptz NOT NULL DEFAULT now(),
    enviado_en timestamptz NOT NULL DEFAULT now(),
    UNIQUE (asignacion_id, estudiante_id)
);
