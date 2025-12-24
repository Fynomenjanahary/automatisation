CREATE SCHEMA IF NOT EXISTS "public";

CREATE SEQUENCE "public".automation_scenarios_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".capability_history_id_seq START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".capability_types_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".device_capabilities_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".device_commands_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".device_types_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".locations_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".n8n_chat_histories_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".smartbox_devices_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".system_events_id_seq START WITH 1 INCREMENT BY 1;

CREATE SEQUENCE "public".system_settings_id_seq AS integer START WITH 1 INCREMENT BY 1;

CREATE TYPE OtpPurpose AS ENUM ('EMAIL_VERIFICATION','PASSWORD_RESET','LOGIN_VERIFICATION');

CREATE TYPE Role AS ENUM ('USER','ADMIN');

CREATE TYPE command_status_enum AS ENUM ('pending','sent','acknowledged','failed','timeout');

CREATE TYPE device_status_enum AS ENUM ('normal','error','maintenance','standby');

CREATE TYPE door_state_enum AS ENUM ('open','closed');

CREATE TYPE event_type_enum AS ENUM ('discovery','connection','disconnection','command','error','warning','info');

CREATE TYPE execution_status_enum AS ENUM ('success','failed','partial');

CREATE TYPE quality_enum AS ENUM ('good','bad','uncertain','timeout');

CREATE TYPE setting_type_enum AS ENUM ('string','integer','boolean','json');

CREATE TYPE severity_enum AS ENUM ('low','medium','high','critical');

CREATE TYPE trigger_type_enum AS ENUM ('time','device_state','manual','webhook');

CREATE TYPE user_role_enum AS ENUM ('admin','user','guest');

CREATE TYPE value_type_enum AS ENUM ('boolean','integer','float','string','color');

CREATE  TABLE "public".automation_scenarios ( 
	id                   serial  NOT NULL  ,
	name                 varchar(200)  NOT NULL  ,
	description          text    ,
	is_active            boolean DEFAULT true   ,
	trigger_type         "public".trigger_type_enum  NOT NULL  ,
	trigger_config       jsonb  NOT NULL  ,
	actions              jsonb  NOT NULL  ,
	conditions           jsonb    ,
	execution_count      integer DEFAULT 0   ,
	last_execution       timestamp    ,
	last_execution_status "public".execution_status_enum    ,
	created_by           varchar(100)    ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	updated_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT automation_scenarios_pkey PRIMARY KEY ( id )
 );

CREATE INDEX idx_active ON "public".automation_scenarios USING  btree ( is_active );

CREATE INDEX idx_trigger_type ON "public".automation_scenarios USING  btree ( trigger_type );

CREATE  TABLE "public".capability_types ( 
	id                   serial  NOT NULL  ,
	capability_code      varchar(50)  NOT NULL  ,
	name                 varchar(100)  NOT NULL  ,
	description          text    ,
	value_type           "public".value_type_enum  NOT NULL  ,
	unit                 varchar(20)    ,
	min_value            numeric(15,6)    ,
	max_value            numeric(15,6)    ,
	allowed_values       jsonb    ,
	is_readable          boolean DEFAULT true   ,
	is_writable          boolean DEFAULT false   ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT capability_types_pkey PRIMARY KEY ( id ),
	CONSTRAINT capability_types_capability_code_key UNIQUE ( capability_code ) 
 );

CREATE  TABLE "public".device_types ( 
	id                   serial  NOT NULL  ,
	type_code            varchar(50)  NOT NULL  ,
	name                 varchar(100)  NOT NULL  ,
	description          text    ,
	icon                 varchar(50)    ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT device_types_pkey PRIMARY KEY ( id ),
	CONSTRAINT device_types_type_code_key UNIQUE ( type_code ) 
 );

CREATE  TABLE "public".locations ( 
	id                   serial  NOT NULL  ,
	name                 varchar(100)  NOT NULL  ,
	description          text    ,
	floor_level          integer DEFAULT 0   ,
	area_m2              numeric(8,2)    ,
	icon                 varchar(50)    ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT locations_pkey PRIMARY KEY ( id )
 );

CREATE  TABLE "public".n8n_chat_histories ( 
	id                   serial  NOT NULL  ,
	session_id           varchar(255)  NOT NULL  ,
	message              jsonb  NOT NULL  ,
	CONSTRAINT n8n_chat_histories_pkey PRIMARY KEY ( id )
 );

CREATE  TABLE "public".smartbox_devices ( 
	id                   serial  NOT NULL  ,
	device_name          varchar(200)  NOT NULL  ,
	location_id          integer    ,
	ip_address           inet    ,
	mac_address          macaddr    ,
	firmware_version     varchar(50)    ,
	manufacturer         varchar DEFAULT 'SmartBox'::character varying   ,
	discovery_topic      varchar(255)  NOT NULL  ,
	command_topic        varchar(255)  NOT NULL  ,
	status_topic         varchar(255)  NOT NULL  ,
	is_online            boolean DEFAULT false   ,
	last_seen            timestamp    ,
	last_discovery       timestamp  NOT NULL  ,
	connection_quality   integer    ,
	is_enabled           boolean DEFAULT true   ,
	user_notes           text    ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	updated_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	device_type_id       integer    ,
	CONSTRAINT smartbox_devices_pkey PRIMARY KEY ( id ),
	CONSTRAINT smartbox_devices_location_id_fkey FOREIGN KEY ( location_id ) REFERENCES "public".locations( id ) ON DELETE SET NULL  ,
	CONSTRAINT fk_smartbox_devices_device_type FOREIGN KEY ( device_type_id ) REFERENCES "public".device_types( id )   
 );

CREATE INDEX idx_location ON "public".smartbox_devices USING  btree ( location_id );

CREATE INDEX idx_online_status ON "public".smartbox_devices USING  btree ( is_online );

CREATE INDEX idx_last_seen ON "public".smartbox_devices USING  btree ( last_seen );

CREATE INDEX idx_devices_online_location ON "public".smartbox_devices USING  btree ( is_online, location_id );

CREATE INDEX idx_smartbox_devices_type_id ON "public".smartbox_devices USING  btree ( device_type_id );

CREATE  TABLE "public".system_events ( 
	id                   bigserial  NOT NULL  ,
	event_type           "public".event_type_enum  NOT NULL  ,
	device_id            integer    ,
	title                varchar(200)  NOT NULL  ,
	description          text    ,
	event_data           jsonb    ,
	severity             "public".severity_enum DEFAULT 'low'::severity_enum   ,
	"timestamp"          timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT system_events_pkey PRIMARY KEY ( id ),
	CONSTRAINT system_events_device_id_fkey FOREIGN KEY ( device_id ) REFERENCES "public".smartbox_devices( id ) ON DELETE CASCADE  
 );

CREATE INDEX idx_event_type ON "public".system_events USING  btree ( event_type );

CREATE INDEX idx_device_timestamp ON "public".system_events USING  btree ( device_id, "timestamp"  DESC );

CREATE INDEX idx_severity_timestamp ON "public".system_events USING  btree ( severity, "timestamp"  DESC );

CREATE INDEX idx_events_recent ON "public".system_events USING  btree ( "timestamp"  DESC, event_type );

CREATE  TABLE "public".system_settings ( 
	id                   serial  NOT NULL  ,
	setting_key          varchar(100)  NOT NULL  ,
	setting_value        text    ,
	setting_type         "public".setting_type_enum DEFAULT 'string'::setting_type_enum   ,
	description          text    ,
	is_user_configurable boolean DEFAULT true   ,
	updated_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT system_settings_pkey PRIMARY KEY ( id ),
	CONSTRAINT system_settings_setting_key_key UNIQUE ( setting_key ) 
 );

CREATE  TABLE "public".users ( 
	id                   text  NOT NULL  ,
	email                text  NOT NULL  ,
	password_hash        text  NOT NULL  ,
	username             text    ,
	"firstName"          text    ,
	"lastName"           text    ,
	"isEmailVerified"    boolean DEFAULT false NOT NULL  ,
	"isActive"           boolean DEFAULT true NOT NULL  ,
	"role"               "public"."Role" DEFAULT 'USER'::"Role" NOT NULL  ,
	"lastLogin"          timestamp(3)    ,
	"createdAt"          timestamp(3) DEFAULT CURRENT_TIMESTAMP NOT NULL  ,
	"updatedAt"          timestamp(3)  NOT NULL  ,
	CONSTRAINT users_pkey PRIMARY KEY ( id )
 );

CREATE UNIQUE INDEX users_email_key ON "public".users ( email );

CREATE  TABLE "public".device_capabilities ( 
	id                   serial  NOT NULL  ,
	device_id            integer  NOT NULL  ,
	capability_code      varchar(50)  NOT NULL  ,
	capability_name      varchar(100)  NOT NULL  ,
	description          text    ,
	state_topic          varchar(255)  NOT NULL  ,
	current_value        text    ,
	last_updated         timestamp    ,
	is_visible           boolean DEFAULT true   ,
	display_order        integer DEFAULT 0   ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	updated_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	capability_type_id   integer    ,
	CONSTRAINT device_capabilities_pkey PRIMARY KEY ( id ),
	CONSTRAINT device_capabilities_device_id_capability_code_key UNIQUE ( device_id, capability_code ) ,
	CONSTRAINT device_capabilities_device_id_fkey FOREIGN KEY ( device_id ) REFERENCES "public".smartbox_devices( id ) ON DELETE CASCADE  ,
	CONSTRAINT fk_device_capabilities_capability_type FOREIGN KEY ( capability_type_id ) REFERENCES "public".capability_types( id )   
 );

CREATE INDEX idx_capability_code ON "public".device_capabilities USING  btree ( capability_code );

CREATE INDEX idx_last_updated ON "public".device_capabilities USING  btree ( last_updated );

CREATE INDEX idx_capabilities_visible ON "public".device_capabilities USING  btree ( is_visible, display_order );

CREATE INDEX idx_device_capabilities_type_id ON "public".device_capabilities USING  btree ( capability_type_id );

CREATE  TABLE "public".device_commands ( 
	id                   serial  NOT NULL  ,
	device_id            integer  NOT NULL  ,
	capability_code      varchar(50)    ,
	command_name         varchar(100)  NOT NULL  ,
	command_value        text  NOT NULL  ,
	status               "public".command_status_enum DEFAULT 'pending'::command_status_enum   ,
	sent_at              timestamp    ,
	response_received_at timestamp    ,
	response_data        jsonb    ,
	error_message        text    ,
	initiated_by         varchar(100)    ,
	source_ip            inet    ,
	created_at           timestamp DEFAULT CURRENT_TIMESTAMP   ,
	CONSTRAINT device_commands_pkey PRIMARY KEY ( id ),
	CONSTRAINT device_commands_device_id_fkey FOREIGN KEY ( device_id ) REFERENCES "public".smartbox_devices( id ) ON DELETE CASCADE  
 );

CREATE INDEX idx_device_status ON "public".device_commands USING  btree ( device_id, status );

CREATE INDEX idx_created_at ON "public".device_commands USING  btree ( created_at );

CREATE INDEX idx_commands_pending ON "public".device_commands USING  btree ( status, created_at ) WHERE (status = 'pending'::command_status_enum);

CREATE  TABLE "public".email_verifications ( 
	id                   text  NOT NULL  ,
	token                text  NOT NULL  ,
	"userId"             text  NOT NULL  ,
	"expiresAt"          timestamp(3)  NOT NULL  ,
	"createdAt"          timestamp(3) DEFAULT CURRENT_TIMESTAMP NOT NULL  ,
	CONSTRAINT email_verifications_pkey PRIMARY KEY ( id ),
	CONSTRAINT "email_verifications_userId_fkey" FOREIGN KEY ( "userId" ) REFERENCES "public".users( id ) ON DELETE CASCADE ON UPDATE CASCADE 
 );

CREATE UNIQUE INDEX email_verifications_token_key ON "public".email_verifications ( token );

CREATE  TABLE "public".otp_codes ( 
	id                   text  NOT NULL  ,
	code                 text  NOT NULL  ,
	"userId"             text  NOT NULL  ,
	purpose              "public"."OtpPurpose"  NOT NULL  ,
	"expiresAt"          timestamp(3)  NOT NULL  ,
	used                 boolean DEFAULT false NOT NULL  ,
	"createdAt"          timestamp(3) DEFAULT CURRENT_TIMESTAMP NOT NULL  ,
	CONSTRAINT otp_codes_pkey PRIMARY KEY ( id ),
	CONSTRAINT "otp_codes_userId_fkey" FOREIGN KEY ( "userId" ) REFERENCES "public".users( id ) ON DELETE CASCADE ON UPDATE CASCADE 
 );

CREATE  TABLE "public".password_resets ( 
	id                   text  NOT NULL  ,
	token                text  NOT NULL  ,
	"userId"             text  NOT NULL  ,
	"expiresAt"          timestamp(3)  NOT NULL  ,
	used                 boolean DEFAULT false NOT NULL  ,
	"createdAt"          timestamp(3) DEFAULT CURRENT_TIMESTAMP NOT NULL  ,
	CONSTRAINT password_resets_pkey PRIMARY KEY ( id ),
	CONSTRAINT "password_resets_userId_fkey" FOREIGN KEY ( "userId" ) REFERENCES "public".users( id ) ON DELETE CASCADE ON UPDATE CASCADE 
 );

CREATE UNIQUE INDEX password_resets_token_key ON "public".password_resets ( token );

CREATE  TABLE "public".refresh_tokens ( 
	id                   text  NOT NULL  ,
	token                text  NOT NULL  ,
	"userId"             text  NOT NULL  ,
	"expiresAt"          timestamp(3)  NOT NULL  ,
	"createdAt"          timestamp(3) DEFAULT CURRENT_TIMESTAMP NOT NULL  ,
	CONSTRAINT refresh_tokens_pkey PRIMARY KEY ( id ),
	CONSTRAINT "refresh_tokens_userId_fkey" FOREIGN KEY ( "userId" ) REFERENCES "public".users( id ) ON DELETE CASCADE ON UPDATE CASCADE 
 );

CREATE UNIQUE INDEX refresh_tokens_token_key ON "public".refresh_tokens ( token );

CREATE  TABLE "public".capability_history ( 
	id                   bigserial  NOT NULL  ,
	device_capability_id integer  NOT NULL  ,
	"value"              text  NOT NULL  ,
	"timestamp"          timestamp  NOT NULL  ,
	quality              "public".quality_enum DEFAULT 'good'::quality_enum   ,
	"source"             varchar DEFAULT 'mqtt'::character varying   ,
	CONSTRAINT capability_history_pkey PRIMARY KEY ( id ),
	CONSTRAINT capability_history_device_capability_id_fkey FOREIGN KEY ( device_capability_id ) REFERENCES "public".device_capabilities( id ) ON DELETE CASCADE ON UPDATE CASCADE 
 );

CREATE INDEX idx_capability_timestamp ON "public".capability_history USING  btree ( device_capability_id, "timestamp"  DESC );

CREATE INDEX idx_history_recent ON "public".capability_history USING  btree ( "timestamp"  DESC );

CREATE TRIGGER update_automation_scenarios_updated_at BEFORE UPDATE ON public.automation_scenarios FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_device_capabilities_updated_at BEFORE UPDATE ON public.device_capabilities FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_smartbox_devices_updated_at BEFORE UPDATE ON public.smartbox_devices FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_system_settings_updated_at BEFORE UPDATE ON public.system_settings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE FUNCTION public.cleanup_old_data()
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
    retention_days INTEGER := 365;
BEGIN
    -- Récupérer la durée de rétention
    SELECT setting_value::INTEGER INTO retention_days 
    FROM system_settings WHERE setting_key = 'history_retention_days';
    
    -- Nettoyer l'historique ancien
    DELETE FROM capability_history 
    WHERE timestamp < NOW() - INTERVAL '1 day' * retention_days;
    
    -- Nettoyer les événements anciens (garder 90 jours)
    DELETE FROM system_events 
    WHERE timestamp < NOW() - INTERVAL '90 days' AND severity IN ('low', 'medium');
    
    -- Nettoyer les commandes anciennes (garder 30 jours)
    DELETE FROM device_commands 
    WHERE created_at < NOW() - INTERVAL '30 days' AND status IN ('acknowledged', 'failed');
    
END;
$function$
;

CREATE OR REPLACE FUNCTION public.register_smartbox_device(p_device_id character varying, p_device_name character varying, p_device_type_code character varying, p_ip_address text, p_mac_address text, p_firmware_version character varying, p_capabilities jsonb DEFAULT NULL::jsonb)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    device_pk INTEGER;
    default_location INTEGER;
    auto_assign_location BOOLEAN := FALSE;
BEGIN
    -- Récupérer les paramètres système
    SELECT setting_value::INTEGER INTO default_location 
    FROM system_settings WHERE setting_key = 'default_location_id';
    
    SELECT setting_value::BOOLEAN INTO auto_assign_location
    FROM system_settings WHERE setting_key = 'auto_assign_location';
    
    -- Insérer ou mettre à jour l'appareil
    INSERT INTO smartbox_devices (
        device_id, device_name, device_type_code, 
        location_id, ip_address, mac_address, firmware_version,
        discovery_topic, command_topic, status_topic,
        is_online, last_discovery
    ) VALUES (
        p_device_id, p_device_name, p_device_type_code,
        CASE WHEN auto_assign_location THEN default_location ELSE NULL END,
        p_ip_address::INET, p_mac_address::MACADDR, p_firmware_version,
        'smartbox/discovery/' || p_device_id,
        'smartbox/' || p_device_id || '/cmd',
        'smartbox/' || p_device_id || '/status',
        TRUE, NOW()
    ) ON CONFLICT (device_id) DO UPDATE SET
        device_name = EXCLUDED.device_name,
        ip_address = EXCLUDED.ip_address,
        mac_address = EXCLUDED.mac_address,
        firmware_version = EXCLUDED.firmware_version,
        is_online = TRUE,
        last_discovery = NOW(),
        last_seen = NOW();
    
    -- Récupérer l'ID de l'appareil
    SELECT id INTO device_pk FROM smartbox_devices WHERE device_id = p_device_id;
    
    -- Log de l'événement
    INSERT INTO system_events (event_type, device_id, title, description, event_data)
    VALUES ('discovery', device_pk, 'Appareil découvert', 
            'Nouvel appareil SmartBox: ' || p_device_name, p_capabilities);
    
    RETURN device_pk;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.update_capability_value(p_device_id character varying, p_capability_code character varying, p_value text, p_quality quality_enum DEFAULT 'good'::quality_enum)
 RETURNS boolean
 LANGUAGE plpgsql
AS $function$
DECLARE
    capability_pk INTEGER;
    device_pk INTEGER;
BEGIN
    -- Récupérer les IDs
    SELECT d.id, dc.id INTO device_pk, capability_pk
    FROM smartbox_devices d
    JOIN device_capabilities dc ON d.id = dc.device_id
    WHERE d.device_id = p_device_id AND dc.capability_code = p_capability_code;
    
    IF capability_pk IS NOT NULL THEN
        -- Mettre à jour la valeur actuelle
        UPDATE device_capabilities 
        SET current_value = p_value, last_updated = NOW()
        WHERE id = capability_pk;
        
        -- Ajouter à l'historique
        INSERT INTO capability_history (device_capability_id, value, timestamp, quality)
        VALUES (capability_pk, p_value, NOW(), COALESCE(p_quality, 'good'));
        
        -- Mettre à jour le last_seen de l'appareil
        UPDATE smartbox_devices 
        SET last_seen = NOW(), is_online = TRUE
        WHERE id = device_pk;
        
        RETURN TRUE;
    END IF;
    
    RETURN FALSE;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
                BEGIN
                    NEW.updated_at = NOW();
                    RETURN NEW;
                END;
                $function$
;

CREATE OR REPLACE FUNCTION public.uuid_generate_v1()
 RETURNS uuid
 LANGUAGE c
 PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_generate_v1$function$
;

CREATE OR REPLACE FUNCTION public.uuid_generate_v1mc()
 RETURNS uuid
 LANGUAGE c
 PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_generate_v1mc$function$
;

CREATE OR REPLACE FUNCTION public.uuid_generate_v3(namespace uuid, name text)
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_generate_v3$function$
;

CREATE OR REPLACE FUNCTION public.uuid_generate_v4()
 RETURNS uuid
 LANGUAGE c
 PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_generate_v4$function$
;

CREATE OR REPLACE FUNCTION public.uuid_generate_v5(namespace uuid, name text)
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_generate_v5$function$
;

CREATE OR REPLACE FUNCTION public.uuid_nil()
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_nil$function$
;

CREATE OR REPLACE FUNCTION public.uuid_ns_dns()
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_ns_dns$function$
;

CREATE OR REPLACE FUNCTION public.uuid_ns_oid()
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_ns_oid$function$
;

CREATE OR REPLACE FUNCTION public.uuid_ns_url()
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_ns_url$function$
;

CREATE OR REPLACE FUNCTION public.uuid_ns_x500()
 RETURNS uuid
 LANGUAGE c
 IMMUTABLE PARALLEL SAFE STRICT
AS '$libdir/uuid-ossp', $function$uuid_ns_x500$function$
;

INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 13, 'power', 'Alimentation', 'État marche/arrêt de l''appareil', 'boolean', '', null, null, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 14, 'brightness', 'Luminosité', 'Niveau de luminosité en pourcentage', 'integer', '%', 0, 100, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 16, 'temperature', 'Température', 'Température en degrés Celsius', 'float', '°C', -50, 100, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 17, 'humidity', 'Humidité', 'Taux d''humidité relative', 'float', '%', 0, 100, null, true, false, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 18, 'timer', 'Minuteur', 'Timer en minutes', 'integer', 'min', 0, 1440, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 19, 'speed', 'Vitesse', 'Vitesse de rotation ou niveau', 'integer', '%', 0, 100, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 20, 'volume', 'Volume', 'Niveau sonore', 'integer', '%', 0, 100, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 21, 'motion', 'Détection Mouvement', 'Présence détectée', 'boolean', '', null, null, null, true, false, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 22, 'door', 'État Porte', 'Porte ouverte/fermée', 'string', '', null, null, null, true, false, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 23, 'power_consumption', 'Consommation', 'Consommation électrique', 'float', 'W', 0, 10000, null, true, false, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 24, 'status', 'Statut', 'État général de l''appareil', 'string', '', null, null, null, true, false, '2025-08-26 03:07:57 pm');
INSERT INTO "public".capability_types( id, capability_code, name, description, value_type, unit, min_value, max_value, allowed_values, is_readable, is_writable, created_at ) VALUES ( 15, 'color', 'Couleur', 'Couleur RGB ou nom de couleur', 'color', '', 0, 255, null, true, true, '2025-08-26 03:07:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 19, 'lampe', 'Lampe Connectée', 'Éclairage intelligent avec contrôle de luminosité', 'lightbulb', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 20, 'thermometre', 'Thermomètre', 'Capteur de température et humidité', 'thermometer', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 21, 'frigo', 'Réfrigérateur', 'Électroménager réfrigération', 'kitchen', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 22, 'four', 'Four', 'Four intelligent avec contrôle température et timer', 'oven', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 23, 'ventilateur', 'Ventilateur', 'Ventilateur avec contrôle de vitesse', 'fan', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 24, 'radiateur', 'Radiateur', 'Chauffage intelligent', 'heater', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 25, 'porte', 'Capteur de Porte', 'Détecteur d''ouverture/fermeture', 'door', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 26, 'mouvement', 'Détecteur de Mouvement', 'Capteur de présence', 'motion', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 27, 'personnalisé', 'Appareil Personnalisé', 'Appareil avec capacités personnalisées', 'device', '2025-08-26 02:13:57 pm');
INSERT INTO "public".device_types( id, type_code, name, description, icon, created_at ) VALUES ( 29, 'lamp', 'Lamp', null, null, '2025-12-02 03:57:41 pm');
INSERT INTO "public".locations( id, name, description, floor_level, area_m2, icon, created_at ) VALUES ( 25, 'salon', '', 1, null, null, '2025-09-13 03:58:51 pm');
INSERT INTO "public".locations( id, name, description, floor_level, area_m2, icon, created_at ) VALUES ( 26, 'jardin', null, 0, null, null, '2025-09-13 03:59:47 pm');
INSERT INTO "public".locations( id, name, description, floor_level, area_m2, icon, created_at ) VALUES ( 27, 'cuisine', null, 0, null, null, '2025-09-13 04:00:01 pm');
INSERT INTO "public".locations( id, name, description, floor_level, area_m2, icon, created_at ) VALUES ( 28, 'chambre parental', null, 0, null, null, '2025-09-13 04:00:17 pm');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 74, '_', '{"type": "ai", "content": "Je n''ai pas pu éteindre la lampe car il y a eu un problème de communication avec l''appareil. Veuillez réessayer plus tard.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 76, '_', '{"type": "ai", "content": "Je n''ai pas pu éteindre la lampe car il y a eu un problème de communication avec l''appareil. Veuillez réessayer plus tard.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 77, '_', '{"type": "human", "content": "éteint ce lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 78, '_', '{"type": "ai", "content": "La lampe du jardin a été éteinte.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 79, '2_345', '{"type": "human", "content": "allumer la lampe dans le jardin ", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 80, '2_345', '{"type": "ai", "content": "J''allume la lampe dans le jardin.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 81, '2_345', '{"type": "human", "content": "allumer la lampe dans le jardin ", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 82, '2_345', '{"type": "ai", "content": "Je ne trouve pas de lampe dans le jardin. Êtes-vous sûr que l''appareil est correctement enregistré et que l''emplacement est correct ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 83, '_', '{"type": "human", "content": "allumer la lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 84, '_', '{"type": "ai", "content": "La lampe du jardin a été allumée avec succès.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 85, '2_345', '{"type": "human", "content": "Etteignez la lampe dans le jardin ", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 86, '2_345', '{"type": "ai", "content": "J''ai éteint la lampe dans le jardin.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 87, '_', '{"type": "human", "content": "coucou", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 88, '_', '{"type": "ai", "content": "Bonjour ! Comment puis-je vous aider ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 89, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 90, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 91, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 92, '2_345', '{"type": "ai", "content": "Hello! How can I assist you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 93, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 94, '2_345', '{"type": "ai", "content": "Hello! How can I help you?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 95, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 96, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 97, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 98, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 99, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 100, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 101, '_', '{"type": "human", "content": "coucou", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 102, '_', '{"type": "ai", "content": "Bonjour ! Comment puis-je vous aider ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 103, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 104, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 105, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 106, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 107, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 108, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 109, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 110, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 111, '2_345', '{"type": "human", "content": "allumer la lampe dans le salon", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 112, '2_345', '{"type": "ai", "content": "Je ne trouve pas de lampe dans le salon. Êtes-vous sûr que l''appareil est correctement enregistré et que l''emplacement est correct ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 113, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 114, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 115, '2_345', '{"type": "human", "content": "allumer la lampe dans la cuisine ", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 37, '_', '{"type": "human", "content": "salut allume la lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 38, '_', '{"type": "ai", "content": "Je n''ai pas trouvé de lampe dans le jardin. Êtes-vous sûr que la lampe est installée dans le jardin ou que le nom de l''appareil est correct ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 39, '_', '{"type": "human", "content": "salut allume la lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 40, '_', '{"type": "ai", "content": "La lampe du jardin a été allumée avec succès.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 41, '_', '{"type": "human", "content": "salut allume la lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 42, '_', '{"type": "ai", "content": "Je n''ai pas trouvé de lampe dans le jardin. Êtes-vous sûr que la lampe est installée dans le jardin ou que le nom de l''appareil est correct ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 43, '_', '{"type": "human", "content": "alors éteint la lampe", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 44, '_', '{"type": "ai", "content": "Je n''ai pas trouvé de lampe allumée. Si vous souhaitez éteindre un appareil spécifique, pourriez-vous me donner plus de détails comme le type d''appareil et son emplacement ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 45, '_', '{"type": "human", "content": "alors éteint la lampe", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 46, '_', '{"type": "ai", "content": "Je n''ai pas pu éteindre la lampe car il y a eu un problème de communication avec l''appareil. Veuillez réessayer plus tard.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 47, '_', '{"type": "human", "content": "alors éteint la lampe", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 48, '_', '{"type": "ai", "content": "Je n''ai pas trouvé de lampe. Pourriez-vous me dire où se trouve la lampe que vous souhaitez éteindre ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 49, '_', '{"type": "human", "content": "dans le jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 50, '_', '{"type": "ai", "content": "Je n''ai pas pu éteindre la lampe car il y a eu un problème de communication avec l''appareil. Veuillez réessayer plus tard.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 51, '_', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 52, '_', '{"type": "ai", "content": "Bonjour ! Comment puis-je vous aider aujourd''hui ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 53, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 54, '2_345', '{"type": "ai", "content": "Hello! How can I help you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 55, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 56, '2_345', '{"type": "ai", "content": "Hello again! Do you have any questions about your smart home devices or anything else?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 57, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 58, '2_345', '{"type": "ai", "content": "Hello! How can I assist you today?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 59, '2_345', '{"type": "human", "content": "hello", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 60, '2_345', '{"type": "ai", "content": "Hello! How can I help you?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 61, '2_345', '{"type": "human", "content": "Qui est l''homme le plus riche du monde ??", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 62, '2_345', '{"type": "ai", "content": "D''après les dernières estimations, Bernard Arnault et sa famille sont considérés comme les personnes les plus riches du monde.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 63, '2_345', '{"type": "human", "content": "allumer la lampe dans le jardin ?", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 64, '2_345', '{"type": "ai", "content": "Il semble que la lampe dans le jardin soit déjà allumée. Son état actuel est ''ON''.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 65, '_', '{"type": "human", "content": "alors éteint la lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 66, '_', '{"type": "ai", "content": "", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 67, '_', '{"type": "human", "content": "alors éteint la lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 68, '_', '{"type": "ai", "content": "Je n''ai pas trouvé de lampe allumée dans le jardin.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 69, '_', '{"type": "human", "content": "listes moi les lampes dans le jardin avec leur état", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 70, '_', '{"type": "ai", "content": "Voici les lampes dans le jardin et leur état actuel :\n* lampe : ON", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 71, '_', '{"type": "human", "content": "éteint ce lampe que tu vien de trouver", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 72, '_', '{"type": "ai", "content": "Je n''ai pas pu éteindre la lampe car il y a eu un problème de communication avec l''appareil. Veuillez réessayer plus tard.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 73, '_', '{"type": "human", "content": "éteint ce lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 75, '_', '{"type": "human", "content": "éteint ce lampe du jardin", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 116, '2_345', '{"type": "ai", "content": "Je ne trouve pas de lampe dans la cuisine. Êtes-vous sûr que l''appareil est correctement enregistré et que l''emplacement est correct ?", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 117, '2_345', '{"type": "human", "content": "allumer la lampe dans le jardin ", "additional_kwargs": {}, "response_metadata": {}}');
INSERT INTO "public".n8n_chat_histories( id, session_id, message ) VALUES ( 118, '2_345', '{"type": "ai", "content": "La lampe dans le jardin est allumée.", "tool_calls": [], "additional_kwargs": {}, "response_metadata": {}, "invalid_tool_calls": []}');
INSERT INTO "public".smartbox_devices( id, device_name, location_id, ip_address, mac_address, firmware_version, manufacturer, discovery_topic, command_topic, status_topic, is_online, last_seen, last_discovery, connection_quality, is_enabled, user_notes, created_at, updated_at, device_type_id ) VALUES ( 4, 'lampe', 26, '10.55.127.145', '50:02:91:46:29:3f', '1.0.0', 'SmartBox', 'smartbox/discovery/lamp_salon_02', 'smartbox/lamp_salon_02/cmd', 'smartbox/lamp_salon_02/status', true, '2025-12-02 03:57:35 pm', '2025-12-01 01:41:54 pm', null, false, null, '2025-08-26 02:34:38 pm', '2025-12-02 03:57:35 pm', 19);
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 5, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: lamp cuisine', '{"color": {"name": "Couleur", "type": "color", "unit": "", "max_value": null, "min_value": null, "value_type": "color", "description": "Couleur RGB", "last_updated": null, "current_value": null, "allowed_values": []}, "power": {"name": "Alimentation", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "État marche/arrêt", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "Luminosité", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Niveau de luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-08-26 02:34:38 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 7, 'disconnection', 4, 'Événement disconnection', 'Appareil lamp cuisine hors ligne', null, 'low', '2025-08-26 02:37:03 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 11, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-03 08:31:02 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 12, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-03 04:41:46 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 13, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-03 04:43:47 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 14, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-04 08:49:43 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 15, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-04 08:52:06 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 16, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-04 03:49:52 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 17, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-04 03:51:55 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 18, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-05 08:34:12 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 19, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-05 08:36:41 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 20, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-05 10:55:25 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 21, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-05 11:27:26 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 22, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-05 06:06:27 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 23, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-05 06:08:28 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 24, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-06 09:35:52 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 25, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-06 09:37:53 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 26, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-06 11:25:12 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 27, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-06 11:27:42 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 28, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-06 02:43:03 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 29, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-06 02:45:26 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 30, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-08 08:47:11 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 31, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-08 08:49:40 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 32, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-08 08:15:45 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 33, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-08 08:18:15 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 34, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-09 02:09:36 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 35, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-09 02:12:06 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 36, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-09 03:38:49 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 37, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-09 03:41:19 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 38, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-09 04:24:09 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 39, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-09 04:26:39 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 40, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-10 07:05:15 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 41, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-10 07:07:15 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 42, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-10 10:36:57 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 43, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-10 10:38:57 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 44, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-10 03:58:28 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 45, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-10 04:00:28 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 46, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-11 04:28:15 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 47, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-11 04:30:44 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 48, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-11 05:21:17 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 49, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-11 05:23:18 pm');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 50, 'discovery', 4, 'Appareil découvert', 'Nouvel appareil SmartBox: Lampe Salon', '{"power": {"name": "power", "type": "power", "unit": "", "max_value": null, "min_value": null, "value_type": "boolean", "description": "Allumer/Éteindre la lampe", "last_updated": null, "current_value": null, "allowed_values": []}, "status": {"name": "status", "type": "status", "unit": "", "max_value": null, "min_value": null, "value_type": "string", "description": "Rapport de statut", "last_updated": null, "current_value": null, "allowed_values": []}, "brightness": {"name": "brightness", "type": "brightness", "unit": "%", "max_value": 100, "min_value": 0, "value_type": "integer", "description": "Luminosité", "last_updated": null, "current_value": null, "allowed_values": []}}', 'low', '2025-09-12 10:04:04 am');
INSERT INTO "public".system_events( id, event_type, device_id, title, description, event_data, severity, "timestamp" ) VALUES ( 51, 'disconnection', 4, 'Événement disconnection', 'Appareil Lampe Salon hors ligne', null, 'low', '2025-09-12 10:06:34 am');
INSERT INTO "public".users( id, email, password_hash, username, "firstName", "lastName", "isEmailVerified", "isActive", "role", "lastLogin", "createdAt", "updatedAt" ) VALUES ( 'cmhbrdm2p0000xfcqeq6bfnt3', 'admin@gmail.com', '$2b$12$/6KAITbCrZLbuJW6jDT8euR1vduiWkSB8M2/77antlrg3OF0dIhcG', null, null, null, false, true, 'USER', '2025-10-29 09:00:19 am', '2025-10-29 08:53:42 am', '2025-10-29 09:00:19 am');
INSERT INTO "public".users( id, email, password_hash, username, "firstName", "lastName", "isEmailVerified", "isActive", "role", "lastLogin", "createdAt", "updatedAt" ) VALUES ( 'cmhbrn88m0002xfojcngcco81', 'test@test.mg', '$2b$12$yjd7CiUA6tFjpsdysiAKV.2hkr7XW1H6MUdAeKY/n5utgJb4pem5W', null, null, null, false, true, 'USER', '2025-10-29 09:03:35 am', '2025-10-29 09:01:11 am', '2025-10-29 09:03:35 am');
INSERT INTO "public".users( id, email, password_hash, username, "firstName", "lastName", "isEmailVerified", "isActive", "role", "lastLogin", "createdAt", "updatedAt" ) VALUES ( 'cmhc1abr90002xfc6sphnvuhp', 'test@test.com', '$2b$12$3h2BNaOp0zJLU6PzMm1iredVXhHB1BI2X2K9/uDeLqyiacMwO82SS', null, null, null, false, true, 'USER', '2025-10-29 01:32:08 pm', '2025-10-29 01:31:05 pm', '2025-10-29 01:32:08 pm');
INSERT INTO "public".users( id, email, password_hash, username, "firstName", "lastName", "isEmailVerified", "isActive", "role", "lastLogin", "createdAt", "updatedAt" ) VALUES ( 'cmhc0ain50000j98p5312k5ho', 'user@example.com', '$2b$12$TUmC5WdUs3H2WFoMKRal4evmhaDVbNTzWtFD7rJlhetX/2GJocjba', null, null, null, false, true, 'USER', '2025-10-29 02:06:03 pm', '2025-10-29 01:03:14 pm', '2025-10-29 02:06:03 pm');
INSERT INTO "public".device_capabilities( id, device_id, capability_code, capability_name, description, state_topic, current_value, last_updated, is_visible, display_order, created_at, updated_at, capability_type_id ) VALUES ( 15, 4, 'status', 'status', 'Rapport de statut', 'smartbox/lamp_salon_02/status', null, null, true, 0, '2025-09-03 08:31:02 am', '2025-10-29 09:38:40 am', 24);
INSERT INTO "public".device_capabilities( id, device_id, capability_code, capability_name, description, state_topic, current_value, last_updated, is_visible, display_order, created_at, updated_at, capability_type_id ) VALUES ( 10, 4, 'color', 'Couleur', 'Couleur RGB', 'smartbox/lamp_salon_02/state/color', null, null, false, 0, '2025-08-26 02:34:38 pm', '2025-10-24 02:39:27 pm', 15);
INSERT INTO "public".device_capabilities( id, device_id, capability_code, capability_name, description, state_topic, current_value, last_updated, is_visible, display_order, created_at, updated_at, capability_type_id ) VALUES ( 20, 4, 'brightness', 'brightness', 'Luminosité', 'smartbox/lamp_salon_02/status/brightness', '20', '2025-12-01 01:43:44 pm', true, 0, '2025-10-23 02:01:37 pm', '2025-12-01 01:43:44 pm', 14);
INSERT INTO "public".device_capabilities( id, device_id, capability_code, capability_name, description, state_topic, current_value, last_updated, is_visible, display_order, created_at, updated_at, capability_type_id ) VALUES ( 8, 4, 'power', 'power', 'Allumer/Éteindre la lampe', 'smartbox/lamp_salon_02/status/power', 'on', '2025-12-02 03:57:44 pm', true, 0, '2025-08-26 02:34:38 pm', '2025-12-02 03:57:44 pm', 13);
INSERT INTO "public".email_verifications( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrdn750002xfcqz52rxwh1', '5538223cb651b9ed560a31ac657f51fefa3b0fb6b8c4c1f4730548118673d259', 'cmhbrdm2p0000xfcqeq6bfnt3', '2025-10-30 08:53:43 am', '2025-10-29 08:53:43 am');
INSERT INTO "public".email_verifications( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrn8jv0004xfoj6havgpmk', '73b4c1ca77de552bc0b188834e2e9d5fcb8ea585faa8074d7b91d4fab9139fbc', 'cmhbrn88m0002xfojcngcco81', '2025-10-30 09:01:11 am', '2025-10-29 09:01:11 am');
INSERT INTO "public".email_verifications( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc0ajq70002j98plf1f6fu2', '584875b55efbc801e3f6c4dfbbc61fa0075dc6f34e36cc5accc6192073aa088a', 'cmhc0ain50000j98p5312k5ho', '2025-10-30 01:03:16 pm', '2025-10-29 01:03:16 pm');
INSERT INTO "public".email_verifications( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc1acda0004xfc68k7c47l6', 'ebcf3fe864f9108d8c7defbf98c71fd80f9d662ab8da02bd40f999198ef25e91', 'cmhc1abr90002xfc6sphnvuhp', '2025-10-30 01:31:06 pm', '2025-10-29 01:31:06 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrfkhs0004xfcq31mvma1s', 'f155ac430e716f85bcdcd4e46184b15174defea518096ce847dddc29629045c39fd3b202022d2e37c1165fd44df88d3a504d5277c9bfaddcbe8f167d0fd9390d', 'cmhbrdm2p0000xfcqeq6bfnt3', '2025-11-05 08:55:13 am', '2025-10-29 08:55:13 am');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrm4pc0001xfojx4fai9p7', 'acbc58f0f118377e6005daaa93fabd025c7d5dfb090fcd086bbca0cd1cd7b8945a4948e844b07c532f02e3634397c8fea0e99ba3b4930186428f8d3f3fad2a1b', 'cmhbrdm2p0000xfcqeq6bfnt3', '2025-11-05 09:00:19 am', '2025-10-29 09:00:19 am');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrobdw0001xfwuzs1ro2se', '1c982030707de8b1f7f1d2044eb484fbc6ea3445b2a9672ebc8fd75b75b6b3990eb3c39573e76e17984da3a0b3f7917c6addde29e92df9c386802c03a7f39a41', 'cmhbrn88m0002xfojcngcco81', '2025-11-05 09:02:01 am', '2025-10-29 09:02:01 am');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrp9sj0003xfwu1fd6vsz4', '566c057573a24f3343be8e2abf78fbfbc661b51ec13c7ba086679dcebb34688f12d36387b4119f17a59130d0448e5c633fe35d1bec161cd3a3f224bc5b842f92', 'cmhbrn88m0002xfojcngcco81', '2025-11-05 09:02:46 am', '2025-10-29 09:02:46 am');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhbrqbdg0005xfwub5iz27bg', '03f74ffd7c8ffe1d8c1a00fde4bf683c4f583e6d2850715733dda8f2aab7e8818bdabe6f464c97677612e6646af025e5abb7c333ed8aae4a0d314b4c349dae70', 'cmhbrn88m0002xfojcngcco81', '2025-11-05 09:03:35 am', '2025-10-29 09:03:35 am');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc0baew0004j98pbt8y55rg', '79a6dcb7dcb7c6e2c0e6ca9e31187ff2e721a11287cf3d9201174bcb0032d7b94712cb18d10f6e0cb3c9fbd44e13710b5607e9fcf411f1eb081462efddf60744', 'cmhc0ain50000j98p5312k5ho', '2025-11-05 01:03:50 pm', '2025-10-29 01:03:50 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc0o4fe0001j93rjhcz80kz', '5ed8af662b3a6fe63db952255d0006e6c5279a152841526ff62b9c27a94b3ca9e006dbdc8ccb4607129a016a096e7ca45603374e00a30f63dd405d3b553cf30a', 'cmhc0ain50000j98p5312k5ho', '2025-11-05 01:13:49 pm', '2025-10-29 01:13:49 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc0oicl0003j93rw1vrdggn', '7f3ad0af173c7a8667c2d730221bd875fe31070b243d3dccb5c94d86e1453e179ad514af5d5cb44234ffae900d9d8a6c45fd6e815fc9f6d89501fc4d5dc43d1d', 'cmhc0ain50000j98p5312k5ho', '2025-11-05 01:14:07 pm', '2025-10-29 01:14:07 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc0v8qr0001j9uqls6bp41w', '42f90c8d827a224312a6aa22baae13f456092622edbd18fd02ca97a06d756448752e710bab98a154b727ed3578b9026f8a745a3bb7828ed3e6915fa37fbe0e0b', 'cmhc0ain50000j98p5312k5ho', '2025-11-05 01:19:21 pm', '2025-10-29 01:19:21 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc19bli0001xfc67sknn3lk', '9ef5af7d748a1830d85c8223e986559f6fddbebb9fb2059d16625d52cd5fe5151beb7b3ef6cbc109f977b77e40f0a7791179d1aa337e8e91680ee4d9653f8002', 'cmhc0ain50000j98p5312k5ho', '2025-11-05 01:30:18 pm', '2025-10-29 01:30:18 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc1botm0006xfc636ajjf20', '76820b76590063a83266e0896aebfc8a2ad2fc3831d971d75b519c090e866a4e24b405ceadfb4594be9277f72c1f5bc12e66e75c7608bbb2786f0775f4910c56', 'cmhc1abr90002xfc6sphnvuhp', '2025-11-05 01:32:08 pm', '2025-10-29 01:32:08 pm');
INSERT INTO "public".refresh_tokens( id, token, "userId", "expiresAt", "createdAt" ) VALUES ( 'cmhc2jamy0003j9uq5cudnbcr', '55f6d29f25e7599f225ad829fcff82140ca57255835c25ed24b5db6561fad31baa042cdc467430f270ade25f2cf2448d1acafa1474063b7531a2eaee636bb42e', 'cmhc0ain50000j98p5312k5ho', '2025-11-05 02:06:03 pm', '2025-10-29 02:06:03 pm');
INSERT INTO "public".capability_history( id, device_capability_id, "value", "timestamp", quality, "source" ) VALUES ( 148, 8, 'off', '1970-01-12 05:17:09 pm', 'good', 'mqtt');
