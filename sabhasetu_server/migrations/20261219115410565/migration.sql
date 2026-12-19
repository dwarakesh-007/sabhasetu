BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "caption_line" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "seq" bigint NOT NULL,
    "sourceLanguage" text NOT NULL,
    "text" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "caption_line_room_idx" ON "caption_line" USING btree ("roomId", "seq");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "room" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "title" text NOT NULL,
    "speakerLanguage" text NOT NULL,
    "active" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "room_code_idx" ON "room" USING btree ("code");


--
-- MIGRATION VERSION FOR sabhasetu
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('sabhasetu', '20261219115410565', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219115410565', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
