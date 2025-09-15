\c my_database; 

CREATE TABLE "users"(
    "id" UUID NOT NULL PRIMARY KEY,
    "name" VARCHAR(255) NOT NULL,
    "password" VARCHAR(255) NOT NULL
);

CREATE TABLE "channels"(
    "id" UUID NOT NULL PRIMARY KEY,
    "channel_name" VARCHAR(255) NOT NULL,
    "type" VARCHAR(255) NOT NULL,
    "created_by" UUID NOT NULL REFERENCES "users"("id")  
);

CREATE TABLE "user_channels"(
    "user_id" UUID NOT NULL REFERENCES "users"("id"),
    "channel_id" UUID NOT NULL REFERENCES "channels"("id"),
    PRIMARY KEY ("user_id", "channel_id")
);

CREATE TABLE "invites"(
    "id" UUID NOT NULL PRIMARY KEY,
    "user_id_from" UUID NOT NULL REFERENCES "users"("id"),
    "user_id_to" UUID NOT NULL REFERENCES "users"("id"),
    "channel_id" UUID NOT NULL REFERENCES "channels"("id"),
    "is_accepted" BOOLEAN NOT NULL 
);

CREATE OR REPLACE FUNCTION subscribe_to_default_channels(user_uuid UUID)
RETURNS VOID AS $$
BEGIN
    INSERT INTO user_channels (user_id, channel_id)
    SELECT user_uuid, id 
    FROM channels 
    WHERE channel_name IN ('General', 'Tech');
END;
$$ LANGUAGE plpgsql;

BEGIN;

INSERT INTO "users" ("id", "name", "password")
VALUES 
('453e8640-5a06-408b-b2a7-7159dd1c74e4', 'admin', '$2y$10$ZkxEdcmSwF7c16x04dOcN.tvDj/WJTHQfb.Apq8gfmQlgs2xZ3dKK');

INSERT INTO "channels" ("id", "channel_name", "type", "created_by")
VALUES 
  ('de31a0e3-c77c-44c9-91b6-302b04c161a1', 'General', 'group', '453e8640-5a06-408b-b2a7-7159dd1c74e4'),
  ('5095d98c-2b5d-445c-93da-a354567656d2', 'Tech', 'tech', '453e8640-5a06-408b-b2a7-7159dd1c74e4');

COMMIT;

CREATE OR REPLACE FUNCTION on_new_user_created()
RETURNS TRIGGER AS $$
BEGIN
    PERFORM subscribe_to_default_channels(NEW.id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_user_insert
AFTER INSERT ON users
FOR EACH ROW
EXECUTE FUNCTION on_new_user_created();

