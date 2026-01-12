--
-- PostgreSQL database dump
--

\restrict QAZluPEWAYfTrhfs0sbM76WtpOBWYj51SGNcnFUeAbLP1GancJZMqBJbyeJJ28Y

-- Dumped from database version 15.6 (Debian 15.6-1.pgdg110+2)
-- Dumped by pg_dump version 15.14 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_updated_at() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_logs (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    action text NOT NULL,
    actor_id uuid,
    description text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.audit_logs OWNER TO postgres;

--
-- Name: distrito; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.distrito (
    id integer NOT NULL,
    nome text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.distrito OWNER TO postgres;

--
-- Name: distrito_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.distrito_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.distrito_id_seq OWNER TO postgres;

--
-- Name: distrito_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.distrito_id_seq OWNED BY public.distrito.id;


--
-- Name: holidays; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.holidays (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    holiday_date date NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.holidays OWNER TO postgres;

--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    type text NOT NULL,
    message text NOT NULL,
    related_entity_id uuid,
    read boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    user_id uuid
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: provincia; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provincia (
    id integer NOT NULL,
    nome text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.provincia OWNER TO postgres;

--
-- Name: provincia_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.provincia_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.provincia_id_seq OWNER TO postgres;

--
-- Name: provincia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.provincia_id_seq OWNED BY public.provincia.id;


--
-- Name: sectors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sectors (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name text NOT NULL,
    unit text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.sectors OWNER TO postgres;

--
-- Name: settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.settings (
    id smallint DEFAULT 1 NOT NULL,
    high_balance_threshold integer DEFAULT 25 NOT NULL,
    leave_year_start date,
    notify_pending boolean DEFAULT false NOT NULL,
    notify_upcoming boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.settings OWNER TO postgres;

--
-- Name: unidade_sanitaria; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.unidade_sanitaria (
    id integer NOT NULL,
    provincia_id integer NOT NULL,
    distrito_id integer NOT NULL,
    nome text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.unidade_sanitaria OWNER TO postgres;

--
-- Name: unidade_sanitaria_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.unidade_sanitaria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.unidade_sanitaria_id_seq OWNER TO postgres;

--
-- Name: unidade_sanitaria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.unidade_sanitaria_id_seq OWNED BY public.unidade_sanitaria.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    worker_id uuid,
    email text NOT NULL,
    display_name text,
    role text NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT users_role_check CHECK ((role = ANY (ARRAY['SUPERVISOR'::text, 'RH'::text, 'ADMIN'::text]))),
    CONSTRAINT users_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text])))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: vacation_request_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vacation_request_history (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    vacation_request_id uuid NOT NULL,
    action text NOT NULL,
    details text,
    performed_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.vacation_request_history OWNER TO postgres;

--
-- Name: vacation_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vacation_requests (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    worker_id uuid NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    approver_id uuid,
    notes text,
    rejection_reason text,
    cancel_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    requested_by uuid,
    business_days integer DEFAULT 0 NOT NULL,
    approved_at timestamp with time zone,
    rejected_at timestamp with time zone,
    cancelled_at timestamp with time zone,
    holiday_days integer DEFAULT 0 NOT NULL,
    weekend_days integer DEFAULT 0 NOT NULL,
    CONSTRAINT vacation_requests_check CHECK ((end_date >= start_date)),
    CONSTRAINT vacation_requests_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text, 'cancelled'::text])))
);


ALTER TABLE public.vacation_requests OWNER TO postgres;

--
-- Name: workers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workers (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    full_name text NOT NULL,
    sector_id uuid NOT NULL,
    "position" text,
    vacation_balance numeric(6,2) DEFAULT 0 NOT NULL,
    supervisor_id uuid,
    status text DEFAULT 'active'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    health_unit_id integer NOT NULL,
    CONSTRAINT workers_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text])))
);


ALTER TABLE public.workers OWNER TO postgres;

--
-- Name: distrito id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.distrito ALTER COLUMN id SET DEFAULT nextval('public.distrito_id_seq'::regclass);


--
-- Name: provincia id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provincia ALTER COLUMN id SET DEFAULT nextval('public.provincia_id_seq'::regclass);


--
-- Name: unidade_sanitaria id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidade_sanitaria ALTER COLUMN id SET DEFAULT nextval('public.unidade_sanitaria_id_seq'::regclass);


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_logs (id, entity_type, entity_id, action, actor_id, description, created_at) FROM stdin;
4f11edbf-84eb-4f93-bea8-f3a06d434b72	sector	ebb399be-befe-4e8a-b2d5-3eef5db65888	create	\N	Sector APSS criado	2025-10-23 11:09:44.587341+00
43f8de91-db4b-48cb-affe-3b7def855fa4	user	18cc1914-e05c-4c8d-8e98-aa7965b42db9	create	\N	Utilizador denilsonmucavele@ccsaude.org.mz criado automaticamente após login Microsoft	2025-10-23 11:19:26.757317+00
4c3453bd-68d0-4adf-b70d-280765351c38	worker	e0f0285c-08b7-4279-af11-313f1ee98ef8	create	\N	Trabalhador Marcos Titonio Junior criado	2025-10-23 12:15:49.100575+00
d18f0b83-e576-4127-8366-ddc29321e235	worker	1d1d01f9-5305-42ef-ab12-d135240144fb	create	\N	Trabalhador Joao Teste Trez criado	2025-10-23 12:36:29.480992+00
56e98e61-b60e-44e7-bfc4-cb00373ce022	worker	a5ff4466-e5bf-4e0d-acd1-13a1e5582e06	create	\N	Trabalhador Marcos Teste Quatro criado	2025-10-23 13:29:28.306338+00
774eaf54-7454-466b-b90c-beae59811444	vacation_request	88888888-8888-8888-8888-888888888888	update	\N	Pedido 88888888-8888-8888-8888-888888888888 atualizado para estado pending	2025-10-23 13:43:48.835504+00
e297307c-4dc7-46c4-8618-571ed644dd25	vacation_request	88888888-8888-8888-8888-888888888888	update	\N	Pedido 88888888-8888-8888-8888-888888888888 atualizado para estado pending	2025-10-23 13:44:03.825775+00
e46f88da-c71e-459f-b354-7a23794ee924	vacation_request	88888888-8888-8888-8888-888888888888	update	\N	Pedido 88888888-8888-8888-8888-888888888888 atualizado para estado pending	2025-10-23 13:44:21.405188+00
ba16feca-8370-4a4e-9500-9e42ce12beab	vacation_request	b3555c40-da47-444e-976d-483a903a3f50	create	\N	Pedido de férias criado para a5ff4466-e5bf-4e0d-acd1-13a1e5582e06	2025-10-23 14:35:01.185029+00
71446e7a-931c-49a8-b217-41a23c8d663c	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-10-23 14:57:23.259746+00
fa4d14fe-df5b-4eed-b287-adfb7d791c8a	vacation_request	b3555c40-da47-444e-976d-483a903a3f50	approve	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido b3555c40-da47-444e-976d-483a903a3f50 aprovado por agnaldosamuel@ccsaude.org.mz	2025-10-23 15:10:54.819349+00
1bd78c1d-dabe-44e9-94aa-56be02225fa8	vacation_request	b3555c40-da47-444e-976d-483a903a3f50	update	\N	Pedido b3555c40-da47-444e-976d-483a903a3f50 atualizado para estado approved	2025-10-23 15:11:14.021018+00
b0899a02-f618-4901-bcd9-1fbb2a6a18f2	user	ea2e41eb-333c-480d-ab56-ae7a357db29a	create	\N	Utilizador his.backups@ccsaude.org.mz criado automaticamente após login Microsoft	2025-10-28 09:45:01.33576+00
9d5626d3-f821-47cd-8ed3-da4e628e2511	worker	21ce4dd0-b61d-4374-ba48-0cab741ea133	create	\N	Trabalhador HIS Backups criado automaticamente durante provisionamento.	2025-10-28 09:45:01.340876+00
d6e4f0fd-2014-432b-8398-77aba122546f	user	9bc9b0e1-014c-4251-82d3-0efb4ea82475	create	\N	Utilizador dhis@ccsaude.org.mz criado automaticamente após login Microsoft	2025-10-28 11:32:02.657755+00
7b82a32e-04eb-4243-ab76-bb51fd29ac33	worker	1d89e8a9-2f24-451d-96af-7c07d2504f77	create	\N	Trabalhador DHIS criado automaticamente durante provisionamento.	2025-10-28 11:32:02.659239+00
7249cc85-ae26-46ab-8411-ffb91fa5d494	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-10-28 12:55:02.642861+00
680be3f1-aeec-4c3e-9d59-7fa40741b27f	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-10-28 12:55:04.568723+00
9dd60a36-1018-42bc-951c-d6ca30f1a2ef	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-10-28 12:55:36.606753+00
52795c37-39a3-43f4-99c2-0d72e2aafc21	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-10-28 14:19:55.153607+00
51ee8b60-2074-41bd-b927-3ed07d822369	worker	a5ff4466-e5bf-4e0d-acd1-13a1e5582e06	update	\N	Trabalhador Marcos Teste Quatro atualizado	2025-10-29 14:47:31.257056+00
8f3f6d63-c1d7-4c59-baba-08267bbef799	worker	e0f0285c-08b7-4279-af11-313f1ee98ef8	update	\N	Trabalhador Marcos Titonio Junior atualizado	2025-10-29 14:47:48.520137+00
0a90134f-b657-44d6-933f-c6a31c198d85	worker	44444444-4444-4444-4444-444444444444	update	\N	Trabalhador Carlos Silva atualizado	2025-10-29 14:48:19.482107+00
890b3951-e573-491f-9338-6f109a3c4bd2	sector	1fe31b53-a1d8-4852-849d-e47d1913c032	create	\N	Sector SMI criado	2025-10-29 14:49:51.546116+00
3a458c28-b30a-4e33-8d5e-a665a49c1ad3	worker	df55a0f2-5627-46b4-a35d-ddbaaeb46f80	create	\N	Trabalhador Marcos  Vinte Quatro criado	2025-10-29 14:50:33.312982+00
e8b37b73-8a0b-4499-b5c1-debd30c31836	worker	df55a0f2-5627-46b4-a35d-ddbaaeb46f80	update	\N	Trabalhador Jorge  Vinte Quatro atualizado	2025-10-29 14:50:48.65004+00
d730a032-dfc3-453c-9b15-0dd34fa1ea49	worker	2a91a527-a3da-4cbc-bc2f-250cdfccbc96	create	\N	Trabalhador Mercia Test 5 criado	2025-10-29 14:52:24.164161+00
2f87112c-2069-4c3b-9ebb-64c1117f712e	vacation_request	c4f53567-228a-47c0-989f-d53d5761b48e	create	\N	Pedido de férias criado para 2a91a527-a3da-4cbc-bc2f-250cdfccbc96	2025-10-29 15:05:15.723119+00
a144a2a8-af21-4185-b272-5be7b2d7a068	vacation_request	c4f53567-228a-47c0-989f-d53d5761b48e	update	\N	Pedido c4f53567-228a-47c0-989f-d53d5761b48e atualizado para estado pending	2025-10-29 15:05:36.534859+00
880b4c81-6753-4bf0-969e-c197848f7065	vacation_request	c4f53567-228a-47c0-989f-d53d5761b48e	approve	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido c4f53567-228a-47c0-989f-d53d5761b48e aprovado por agnaldosamuel@ccsaude.org.mz	2025-10-29 15:06:48.158643+00
f2b75cc6-ab27-443f-a46f-c49bab01f43c	vacation_request	6f7cd826-8517-4f02-b79c-39d21e395645	create	\N	Pedido de férias criado para 2a91a527-a3da-4cbc-bc2f-250cdfccbc96	2025-10-29 15:30:04.654982+00
4fa7a87a-1dec-40b6-b1fb-4ff4330f90ee	vacation_request	6f7cd826-8517-4f02-b79c-39d21e395645	approve	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido 6f7cd826-8517-4f02-b79c-39d21e395645 aprovado por agnaldosamuel@ccsaude.org.mz	2025-10-29 15:31:42.94408+00
ea539d80-31c0-476c-b21a-dd6c168136ad	worker	ba968199-1cbc-4687-91be-e96157c70c16	create	\N	Trabalhador Ana Flavia 32 criado	2025-10-31 06:33:49.136083+00
96ed23c1-d2c8-4419-806b-43636cef4ccb	vacation_request	d3d984a0-df8f-4c5d-bba7-be718a2c02b0	create	\N	Pedido de férias criado para ba968199-1cbc-4687-91be-e96157c70c16	2025-10-31 07:25:27.153465+00
c33f93e1-b2da-42b7-b621-0db1b7dedd2d	vacation_request	d3d984a0-df8f-4c5d-bba7-be718a2c02b0	reject	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido d3d984a0-df8f-4c5d-bba7-be718a2c02b0 rejeitado por agnaldosamuel@ccsaude.org.mz	2025-10-31 07:49:32.505871+00
30b3fc30-b5b7-4c84-853b-5d1bacc4ffd8	vacation_request	88888888-8888-8888-8888-888888888888	reject	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido 88888888-8888-8888-8888-888888888888 rejeitado por agnaldosamuel@ccsaude.org.mz	2025-10-31 07:49:37.347635+00
7e71e1b0-80ba-44b4-8274-7d073da5b730	vacation_request	e1bc39ca-9c84-4bb4-a40c-d6755a232228	create	\N	Pedido de férias criado para ba968199-1cbc-4687-91be-e96157c70c16	2025-10-31 07:58:08.34389+00
310c261b-40af-479e-83dc-a77f325201ab	vacation_request	e1bc39ca-9c84-4bb4-a40c-d6755a232228	reject	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido e1bc39ca-9c84-4bb4-a40c-d6755a232228 rejeitado por agnaldosamuel@ccsaude.org.mz	2025-10-31 08:00:04.038295+00
95353e67-8223-4dcd-b66f-6a299e517f73	vacation_request	cc29f93c-98fc-4173-a1eb-b73a9c2d38d5	create	\N	Pedido de férias criado para ba968199-1cbc-4687-91be-e96157c70c16	2025-10-31 09:15:30.11707+00
a81e273f-2f11-449d-92c4-76e202eced9b	vacation_request	cc29f93c-98fc-4173-a1eb-b73a9c2d38d5	approve	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido cc29f93c-98fc-4173-a1eb-b73a9c2d38d5 aprovado por agnaldosamuel@ccsaude.org.mz	2025-10-31 09:31:35.433166+00
56f9395f-197c-42fd-bd86-7999d008d02e	sector	ac775add-19ff-4400-a7bd-f855338fcfe8	create	\N	Sector ATS criado	2025-10-31 10:20:05.542991+00
d58dad9b-edfe-44dd-81e4-1f0442f8019a	sector	05f95a39-f726-499c-94e6-1ff3f3028113	create	\N	Sector CT criado	2025-10-31 10:20:22.962849+00
be37ecef-2e21-4bcf-8295-fb0ccc9e328a	sector	573b3946-fd09-4eda-acd1-3b98feac05ec	create	\N	Sector TB criado	2025-10-31 10:20:47.968197+00
f73ee619-936e-46c4-b5ea-dd0d5e85d959	sector	fc4eaa96-4aed-4048-b459-dbe5fff45964	create	\N	Sector FARMACIA criado	2025-10-31 10:20:59.432412+00
72e08a19-bb5f-46b2-baa8-9ec82d7b87ae	sector	11111111-1111-1111-1111-111111111111	update	\N	Sector RH atualizado	2025-10-31 10:21:17.119204+00
b30e6f85-30d1-4362-b3d4-03b75539e06d	sector	ebb399be-befe-4e8a-b2d5-3eef5db65888	update	\N	Sector APSS atualizado	2025-10-31 10:21:23.799359+00
e4f28195-cff4-4015-bc4c-7f8532913a80	sector	22222222-2222-2222-2222-222222222222	update	\N	Sector Operações atualizado	2025-10-31 10:21:34.132328+00
089f124d-1bdd-4a99-81c5-2788f6e6e629	sector	22222222-2222-2222-2222-222222222222	update	\N	Sector Operações atualizado	2025-10-31 10:21:44.244752+00
03351a1a-be1e-4a83-ac94-324053d22608	sector	22222222-2222-2222-2222-222222222222	update	\N	Sector Operações atualizado	2025-10-31 10:21:48.966597+00
43560fd4-a5a3-457c-8b7a-05e720966ff6	sector	22222222-2222-2222-2222-222222222222	update	\N	Sector Operações atualizado	2025-10-31 10:21:49.645626+00
dd00abe4-838c-4ee2-9ede-01012ce99432	vacation_request	edfe889e-b1c6-4f73-917f-c7bc5edd5d41	create	\N	Pedido de férias criado para df55a0f2-5627-46b4-a35d-ddbaaeb46f80	2025-10-31 10:29:23.742895+00
1ccc2ccc-3fd7-4142-a9e3-7e94f6eb2f9a	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-11-03 09:32:37.460105+00
3d0f5c0d-4c1c-46e7-90cc-d8090a2ebf08	vacation_request	edfe889e-b1c6-4f73-917f-c7bc5edd5d41	approve	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido edfe889e-b1c6-4f73-917f-c7bc5edd5d41 aprovado por agnaldosamuel@ccsaude.org.mz	2025-11-03 09:33:39.328665+00
5f24367f-2251-4c8a-98b6-f4461791acb5	vacation_request	56587b04-da0f-46de-be05-ba1348699548	create	\N	Pedido de férias criado para c5b77ccc-af5b-4311-a309-26e7d3989815	2025-11-03 09:34:38.475251+00
48644b6a-195c-446d-a919-b22cef1aaa86	sector	22222222-2222-2222-2222-222222222222	update	\N	Sector OPERACOES atualizado	2025-11-03 09:59:32.148154+00
8502afea-c34a-4ee2-98c4-e17798454ed9	sector	22222222-2222-2222-2222-222222222222	update	\N	Sector OPERACOES atualizado	2025-11-03 10:22:50.875757+00
7a1293bc-f252-47f6-8e3b-70e3b6e37b60	sector	ebb399be-befe-4e8a-b2d5-3eef5db65888	update	\N	Sector APSS atualizado	2025-11-03 10:22:54.306859+00
ef6cf272-f347-4d31-99b1-8710e851abeb	sector	ebb399be-befe-4e8a-b2d5-3eef5db65888	update	\N	Sector APSS atualizado	2025-11-03 10:22:55.824505+00
52256797-1792-468f-bdb8-5ba83c912f0d	sector	ebb399be-befe-4e8a-b2d5-3eef5db65888	update	\N	Sector APSS atualizado	2025-11-03 10:23:03.466938+00
0eec242a-086f-47d0-b77e-2d99ec522746	worker	33333333-3333-3333-3333-333333333333	update	\N	Trabalhador Ana Pereira atualizado	2025-11-03 12:04:53.462699+00
e2acf964-9faf-4529-a728-a296b5a49088	worker	03b0f5c3-07b4-40c6-8565-cb20366aaf86	update	\N	Trabalhador Colaborador STS II atualizado	2025-11-03 14:22:19.304137+00
4f75b1d3-80e7-42e9-9f08-418f0b72afad	worker	5de2c5b6-e8d3-4948-a17f-804ccbb3cc5d	update	\N	Trabalhador Colaborador STS III atualizado	2025-11-03 14:22:26.540128+00
12df2673-8330-4300-9b3c-b51b5294a418	worker	228af355-6800-4dfc-89dc-1eb5f83e2cb4	update	\N	Trabalhador Colaborador STS V atualizado	2025-11-03 14:22:36.129459+00
8dc7c7db-8c2e-4e7e-ba33-f6d87f6c06b1	worker	228af355-6800-4dfc-89dc-1eb5f83e2cb4	update	\N	Trabalhador Colaborador STS V atualizado	2025-11-03 14:22:42.885861+00
6672cf90-4b6b-42b4-9f35-6836b5882142	worker	feaadea0-6371-41bf-a4a8-1ada97bba1b9	update	\N	Trabalhador Colaborador STS IV atualizado	2025-11-03 14:22:53.879569+00
e8b151bd-020c-45d8-853e-afd901d1fc95	worker	cd6d4e36-cd46-4b38-b475-6c6b004374cf	update	\N	Trabalhador Colaborador STS I atualizado	2025-11-03 14:23:09.465804+00
0cc84bfe-bb1b-40c5-a1c7-1ad7fa8e989e	worker	5de2c5b6-e8d3-4948-a17f-804ccbb3cc5d	update	\N	Trabalhador Colaborador STS III atualizado	2025-11-03 14:23:14.593539+00
ffc3726d-2897-4f47-bbcb-bde08dea4df2	worker	5de2c5b6-e8d3-4948-a17f-804ccbb3cc5d	update	\N	Trabalhador Colaborador STS III atualizado	2025-11-03 14:23:18.501058+00
51ca266d-e790-45e1-8157-0c87d099fe8f	worker	feaadea0-6371-41bf-a4a8-1ada97bba1b9	update	\N	Trabalhador Colaborador STS IV atualizado	2025-11-03 14:23:22.874803+00
6ea207f3-b367-447e-b1a1-6c9483509b48	worker	5de2c5b6-e8d3-4948-a17f-804ccbb3cc5d	update	\N	Trabalhador Colaborador STS III atualizado	2025-11-03 14:23:26.592913+00
bc296aa3-8c1d-4c17-a555-628e83bbdcba	worker	feaadea0-6371-41bf-a4a8-1ada97bba1b9	update	\N	Trabalhador Colaborador STS IV atualizado	2025-11-03 14:23:30.63324+00
6c8237a9-4c84-4e74-b15b-80c57fcadd86	worker	a26941cc-8add-4038-af94-f2013b854b8e	update	\N	Trabalhador Colaborador STS IX atualizado	2025-11-03 14:23:39.242483+00
3b1736e3-4597-4cbe-a9eb-45683ab71d94	worker	d6b04e65-65f3-4b31-93a8-436088bd7c89	update	\N	Trabalhador Colaborador STS VIII atualizado	2025-11-03 14:23:46.765574+00
2e69d00e-8c8d-4056-8f84-4c85994616e4	worker	03da8555-2460-47ea-a2db-4c9cef251664	update	\N	Trabalhador Colaborador STS X atualizado	2025-11-03 14:23:52.232452+00
45e3b86d-a050-4a4d-bb80-1e181d115fee	vacation_request	65cfa037-087f-4b03-9dc3-aa94446f5824	create	\N	Pedido de férias criado para 1d1d01f9-5305-42ef-ab12-d135240144fb	2025-11-13 12:53:46.979979+00
5129083b-f2b7-45ba-8602-c469a1288605	vacation_request	65cfa037-087f-4b03-9dc3-aa94446f5824	approve	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee	Pedido 65cfa037-087f-4b03-9dc3-aa94446f5824 aprovado por saluamamade@ccsaude.org.mz	2025-11-13 12:58:44.936197+00
77b1f910-f076-44ea-95a3-a09ba8bdc9a8	vacation_request	09e77c20-e225-4270-b576-15e7966e274c	create	\N	Pedido de férias criado para df55a0f2-5627-46b4-a35d-ddbaaeb46f80	2025-11-13 13:00:12.586543+00
6fd83395-2918-4293-bd6b-f3725b5da91d	vacation_request	09e77c20-e225-4270-b576-15e7966e274c	approve	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee	Pedido 09e77c20-e225-4270-b576-15e7966e274c aprovado por saluamamade@ccsaude.org.mz	2025-11-13 13:00:16.724683+00
431252b6-bdab-4926-8c88-05f54b181605	sector	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	create	\N	Sector LABORATORIO criado	2025-11-13 14:43:55.026476+00
022aa2c5-edbb-4ea7-bdb8-ec0e552dc294	sector	e88e4840-2c12-4a97-be86-f4c1619a7883	create	\N	Sector QI criado	2025-11-13 14:44:13.278665+00
bb4723e7-c7d0-4175-9343-3b7c41e49c54	sector	f460430f-d842-40a4-8712-293ecb80546d	create	\N	Sector PMTCT criado	2025-11-13 14:46:20.910755+00
64948230-b36e-4fd7-ae2d-68d77cb1f33c	sector	4c58cd90-41dd-4017-900b-014e2e83fbeb	create	\N	Sector M&A criado	2025-11-13 15:11:15.870431+00
42068e74-3fcf-42e6-8074-e6a307bbb56f	sector	d4be1c0a-e79b-473a-bb51-54080880b04e	create	\N	Sector C&T criado	2025-11-13 15:11:38.796131+00
7aa523ff-9657-44bb-b3c2-c9c535a5b2a1	sector	05f95a39-f726-499c-94e6-1ff3f3028113	update	\N	Sector C&T Pediatria atualizado	2025-11-13 15:13:08.894693+00
1bdff7f0-5e7f-4782-a859-174f30c3bfa5	sector	f9ba8856-f57f-43e7-8755-517bd060c18c	create	\N	Sector Clínica da UEM criado	2025-11-18 07:57:45.184449+00
ab00f593-9f8c-473e-a605-45fb0bcc7634	sector	4dde77b4-7cdf-44d9-a438-25c45b8be9ed	create	\N	Sector CACUM criado	2025-11-18 09:35:37.206535+00
2fdcc950-3b9e-48e3-a09f-77368ef6bca4	worker	dbbc2b71-dee8-4f7b-8f3e-df6f380048b9	create	\N	Trabalhador Colaborador Teste criado	2025-11-18 14:54:10.569421+00
bb31d78b-973f-4553-883d-4d86928bcafa	vacation_request	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	create	\N	Pedido de férias criado para dbbc2b71-dee8-4f7b-8f3e-df6f380048b9	2025-11-18 15:10:05.653824+00
e28226b8-1bb4-40fa-9836-f25f086a4713	vacation_request	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	approve	dddddddd-dddd-dddd-dddd-dddddddddddd	Pedido aa298b82-ab34-48cc-b08e-59bf27cdf3a9 aprovado por agnaldosamuel@ccsaude.org.mz	2025-11-18 15:10:14.434082+00
\.


--
-- Data for Name: distrito; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.distrito (id, nome, is_active, created_at, updated_at) FROM stdin;
2	Kamavota	t	2025-10-28 14:20:44.795943+00	2025-10-28 14:20:44.795943+00
4	Katembe	t	2025-10-29 07:40:37.037629+00	2025-10-29 07:40:37.037629+00
5	Kanyaca	t	2025-10-29 07:46:56.038019+00	2025-10-29 07:46:56.038019+00
6	Nlhamankulu	t	2025-10-29 08:00:33.614825+00	2025-10-29 08:00:33.614825+00
8	Kamaxakeni	t	2025-10-29 08:00:46.964989+00	2025-10-29 08:00:46.964989+00
9	Kamubukwana	t	2025-10-29 08:00:51.088529+00	2025-10-29 08:00:51.088529+00
10	Kampfumu	t	2025-10-29 08:01:54.038889+00	2025-10-29 08:01:54.038889+00
1	Genérico	t	2025-10-28 14:15:34.238611+00	2025-11-03 09:33:03.685585+00
\.


--
-- Data for Name: holidays; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.holidays (id, holiday_date, description, is_active, created_at, updated_at) FROM stdin;
131dc8da-f2bf-4730-984f-5fd009cb2d6d	2025-12-25	Natal	t	2025-10-31 06:46:20.701529+00	2025-10-31 06:46:20.701529+00
32fa50d4-3c24-431e-90c0-1e93ed9d9109	2025-12-31	Final de Ano	t	2025-10-31 06:46:35.561215+00	2025-10-31 06:46:35.561215+00
f21e5693-0b7b-4ca4-9261-24b41d3aca4e	2026-01-01	Tolerancia Final de Ano	t	2025-10-31 06:47:00.331554+00	2025-10-31 06:47:00.331554+00
e947d599-70bc-466c-b9f5-d4cfe51d2ade	2025-11-10	Dia da Cidade De Maputo	t	2025-10-31 06:45:27.380735+00	2025-10-31 07:59:05.92012+00
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, type, message, related_entity_id, read, created_at, updated_at, user_id) FROM stdin;
99999999-9999-9999-9999-999999999999	approval	Pedido de férias vac-002 aguarda aprovação.	88888888-8888-8888-8888-888888888888	t	2025-10-22 10:39:25.28465+00	2025-10-22 13:08:32.278008+00	\N
d9ae6d2d-b826-4b6a-b38c-703f9003d8d1	approval	Pedido de férias b3555c40-da47-444e-976d-483a903a3f50 aprovado.	b3555c40-da47-444e-976d-483a903a3f50	f	2025-10-23 15:10:54.832926+00	2025-10-23 15:10:54.832926+00	\N
2fc2f2cb-ca4d-42bf-8fe5-91fc3d5f5813	approval	Pedido de férias c4f53567-228a-47c0-989f-d53d5761b48e aprovado.	c4f53567-228a-47c0-989f-d53d5761b48e	f	2025-10-29 15:06:48.172061+00	2025-10-29 15:06:48.172061+00	\N
47cb8e4a-acb1-4c21-8e91-141e2271e95a	approval	Pedido de férias 6f7cd826-8517-4f02-b79c-39d21e395645 aprovado.	6f7cd826-8517-4f02-b79c-39d21e395645	f	2025-10-29 15:31:42.959998+00	2025-10-29 15:31:42.959998+00	\N
a95289f1-37cb-41aa-964e-31ef78e09409	approval	Pedido de férias cc29f93c-98fc-4173-a1eb-b73a9c2d38d5 aprovado.	cc29f93c-98fc-4173-a1eb-b73a9c2d38d5	t	2025-10-31 09:31:35.444794+00	2025-11-03 12:05:55.780203+00	dddddddd-dddd-dddd-dddd-dddddddddddd
c0e26d7c-61d0-4fe2-b587-9996027998bb	approval	Pedido de férias edfe889e-b1c6-4f73-917f-c7bc5edd5d41 aprovado.	edfe889e-b1c6-4f73-917f-c7bc5edd5d41	t	2025-11-03 09:33:39.344942+00	2025-11-03 12:05:58.461329+00	dddddddd-dddd-dddd-dddd-dddddddddddd
793d4041-ebb4-4bb1-a2c0-b9ee80182102	vacation-upcoming	Férias de Ana Flavia 32 começam hoje.	cc29f93c-98fc-4173-a1eb-b73a9c2d38d5	f	2025-11-03 14:20:28.130139+00	2025-11-03 14:20:28.130139+00	dddddddd-dddd-dddd-dddd-dddddddddddd
65baa9db-a3f7-4aa3-811a-e7edcbe8a40c	vacation-upcoming	Férias de Mercia Test 5 começam em 7 dia(s).	6f7cd826-8517-4f02-b79c-39d21e395645	f	2025-11-03 14:20:28.129707+00	2025-11-03 14:20:28.129707+00	dddddddd-dddd-dddd-dddd-dddddddddddd
d0d1cc4b-3588-44e9-a43e-f58448dfbe54	vacation-upcoming	Férias de Jorge  Vinte Quatro começam em 5 dia(s).	edfe889e-b1c6-4f73-917f-c7bc5edd5d41	f	2025-11-13 12:48:24.21451+00	2025-11-13 12:48:24.21451+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
02bff36f-dc22-45ff-8ef9-867257d2820d	vacation-pending	Pedido de férias Joao Teste Trez (2025-11-27 a 2025-12-04) aguarda aprovação.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:53:47.074822+00	2025-11-13 12:53:47.074822+00	ffffffff-ffff-ffff-ffff-ffffffffffff
3b479ab2-ac3a-44ee-8f3b-4f11323f1976	vacation-pending	Pedido de férias Joao Teste Trez (2025-11-27 a 2025-12-04) aguarda aprovação.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:53:47.074595+00	2025-11-13 12:53:47.074595+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
c1d690b1-54cc-47b2-ab36-a0f5793f5bef	vacation-pending	Pedido de férias Joao Teste Trez (2025-11-27 a 2025-12-04) aguarda aprovação.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:53:47.074949+00	2025-11-13 12:53:47.074949+00	dddddddd-dddd-dddd-dddd-dddddddddddd
07f45a1c-37af-4bfe-8578-0489877664d8	vacation-pending	Pedido de férias Joao Teste Trez (2025-11-27 a 2025-12-04) aguarda aprovação.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:53:47.080987+00	2025-11-13 12:53:47.080987+00	0ef0d4a1-7e8a-44b1-9e56-c3e27831d213
c21edc30-7840-4ee6-bc7c-cdfb2c3819d4	vacation-approved	Pedido de férias Joao Teste Trez (2025-11-26 a 2025-12-03) foi aprovado.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:58:45.034453+00	2025-11-13 12:58:45.034453+00	0ef0d4a1-7e8a-44b1-9e56-c3e27831d213
a5351804-43ed-435b-99b9-099e01171c6b	vacation-approved	Pedido de férias Joao Teste Trez (2025-11-26 a 2025-12-03) foi aprovado.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:58:45.034747+00	2025-11-13 12:58:45.034747+00	ffffffff-ffff-ffff-ffff-ffffffffffff
182307ef-7a0a-4050-b7f2-07f89129c1ed	vacation-approved	Pedido de férias Joao Teste Trez (2025-11-26 a 2025-12-03) foi aprovado.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:58:44.947744+00	2025-11-13 12:58:45.034555+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
cc9fc384-8c65-4c59-8ee5-be36d4ebf832	vacation-approved	Pedido de férias Joao Teste Trez (2025-11-26 a 2025-12-03) foi aprovado.	65cfa037-087f-4b03-9dc3-aa94446f5824	f	2025-11-13 12:58:45.037841+00	2025-11-13 12:58:45.037841+00	dddddddd-dddd-dddd-dddd-dddddddddddd
b1790846-4bd3-4ba0-a054-5b08c853548b	vacation-pending	Pedido de férias Jorge  Vinte Quatro (2025-12-01 a 2025-12-08) aguarda aprovação.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:12.673318+00	2025-11-13 13:00:12.673318+00	0ef0d4a1-7e8a-44b1-9e56-c3e27831d213
3526a584-e4b7-4aa4-83b3-6182cc3d3f75	vacation-pending	Pedido de férias Jorge  Vinte Quatro (2025-12-01 a 2025-12-08) aguarda aprovação.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:12.674094+00	2025-11-13 13:00:12.674094+00	ffffffff-ffff-ffff-ffff-ffffffffffff
6cf2e449-4793-4bc9-99d9-4ef22e478cf0	vacation-pending	Pedido de férias Jorge  Vinte Quatro (2025-12-01 a 2025-12-08) aguarda aprovação.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:12.677927+00	2025-11-13 13:00:12.677927+00	dddddddd-dddd-dddd-dddd-dddddddddddd
460cbd35-d9ff-4825-b36d-0acdf5336201	vacation-pending	Pedido de férias Jorge  Vinte Quatro (2025-12-01 a 2025-12-08) aguarda aprovação.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:12.678637+00	2025-11-13 13:00:12.678637+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
8b3935b1-cc7b-49e3-a0c4-b4bcc5d52270	vacation-approved	Pedido de férias Jorge  Vinte Quatro (2025-11-30 a 2025-12-07) foi aprovado.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:16.743962+00	2025-11-13 13:00:16.743962+00	0ef0d4a1-7e8a-44b1-9e56-c3e27831d213
28be7af9-bae1-4652-ab1c-8da63b49b920	vacation-approved	Pedido de férias Jorge  Vinte Quatro (2025-11-30 a 2025-12-07) foi aprovado.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:16.744335+00	2025-11-13 13:00:16.744335+00	dddddddd-dddd-dddd-dddd-dddddddddddd
186f2aaa-d583-4eee-b7e7-21087f7c2f75	vacation-approved	Pedido de férias Jorge  Vinte Quatro (2025-11-30 a 2025-12-07) foi aprovado.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:16.744781+00	2025-11-13 13:00:16.744781+00	ffffffff-ffff-ffff-ffff-ffffffffffff
fdb45ccd-95ec-4a82-bf12-c5ce084c2efe	vacation-approved	Pedido de férias Jorge  Vinte Quatro (2025-11-30 a 2025-12-07) foi aprovado.	09e77c20-e225-4270-b576-15e7966e274c	f	2025-11-13 13:00:16.731674+00	2025-11-13 13:00:16.744497+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
433e16f4-d523-494c-89c8-dd2ddbb7fd92	vacation-pending	Pedido de férias Colaborador Teste (2025-11-28 a 2025-12-05) aguarda aprovação.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:05.737045+00	2025-11-18 15:10:05.737045+00	0ef0d4a1-7e8a-44b1-9e56-c3e27831d213
8f9a3f93-e944-43b0-821e-7f9d5a1ac115	vacation-pending	Pedido de férias Colaborador Teste (2025-11-28 a 2025-12-05) aguarda aprovação.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:05.737+00	2025-11-18 15:10:05.737+00	dddddddd-dddd-dddd-dddd-dddddddddddd
fc22ab30-7dd8-444c-9bfd-d2d279b57ae9	vacation-pending	Pedido de férias Colaborador Teste (2025-11-28 a 2025-12-05) aguarda aprovação.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:05.742541+00	2025-11-18 15:10:05.742541+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
6eaa1539-3e2f-4100-9624-dcfa432d7c3f	vacation-pending	Pedido de férias Colaborador Teste (2025-11-28 a 2025-12-05) aguarda aprovação.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:05.679784+00	2025-11-18 15:10:05.737436+00	ffffffff-ffff-ffff-ffff-ffffffffffff
663757e4-757f-4aac-af3d-07822cfe6a35	vacation-approved	Pedido de férias Colaborador Teste (2025-11-27 a 2025-12-04) foi aprovado.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:14.457273+00	2025-11-18 15:10:14.457273+00	ffffffff-ffff-ffff-ffff-ffffffffffff
860a2db9-2f98-47ff-a65f-6db67be895cd	vacation-approved	Pedido de férias Colaborador Teste (2025-11-27 a 2025-12-04) foi aprovado.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:14.458041+00	2025-11-18 15:10:14.458041+00	eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee
573e1560-59d9-4eab-a3b1-758ff0633e5c	vacation-approved	Pedido de férias Colaborador Teste (2025-11-27 a 2025-12-04) foi aprovado.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:14.45814+00	2025-11-18 15:10:14.45814+00	ffffffff-ffff-ffff-ffff-ffffffffffff
c141e30c-1c5b-4e4a-9e71-5dfae191a816	vacation-approved	Pedido de férias Colaborador Teste (2025-11-27 a 2025-12-04) foi aprovado.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:14.458352+00	2025-11-18 15:10:14.458352+00	0ef0d4a1-7e8a-44b1-9e56-c3e27831d213
37ab8fec-4850-4fb5-a9fb-0d88d9a58ed8	vacation-approved	Pedido de férias Colaborador Teste (2025-11-27 a 2025-12-04) foi aprovado.	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	f	2025-11-18 15:10:14.44545+00	2025-11-18 15:10:14.457814+00	dddddddd-dddd-dddd-dddd-dddddddddddd
\.


--
-- Data for Name: provincia; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.provincia (id, nome, is_active, created_at, updated_at) FROM stdin;
2	Maputo	t	2025-10-28 14:20:17.425171+00	2025-10-28 14:20:17.425171+00
7	Gaza	t	2025-10-29 06:41:16.949341+00	2025-10-29 06:41:16.949341+00
1	Genérica	t	2025-10-28 14:15:34.226826+00	2025-11-03 09:32:56.822968+00
\.


--
-- Data for Name: sectors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sectors (id, name, unit, is_active, created_at, updated_at) FROM stdin;
1fe31b53-a1d8-4852-849d-e47d1913c032	SMI	\N	t	2025-10-29 14:49:51.512192+00	2025-10-29 14:49:51.512192+00
ac775add-19ff-4400-a7bd-f855338fcfe8	ATS	\N	t	2025-10-31 10:20:05.509636+00	2025-10-31 10:20:05.509636+00
573b3946-fd09-4eda-acd1-3b98feac05ec	TB	\N	t	2025-10-31 10:20:47.936224+00	2025-10-31 10:20:47.936224+00
fc4eaa96-4aed-4048-b459-dbe5fff45964	FARMACIA	\N	t	2025-10-31 10:20:59.402515+00	2025-10-31 10:20:59.402515+00
11111111-1111-1111-1111-111111111111	RH	Sede Central	t	2025-10-22 10:39:25.260942+00	2025-10-31 10:21:17.067674+00
088c2fa4-a914-4d24-a874-5c94e638c2c3	GENERICO	Default	t	2025-10-28 09:35:35.013+00	2025-11-03 08:44:26.542547+00
22222222-2222-2222-2222-222222222222	OPERACOES		t	2025-10-22 10:39:25.260942+00	2025-11-03 10:22:50.811043+00
ebb399be-befe-4e8a-b2d5-3eef5db65888	APSS		t	2025-10-23 11:09:44.553897+00	2025-11-03 10:23:03.464605+00
636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	LABORATORIO	\N	t	2025-11-13 14:43:54.990577+00	2025-11-13 14:43:54.990577+00
e88e4840-2c12-4a97-be86-f4c1619a7883	QI	\N	t	2025-11-13 14:44:13.249582+00	2025-11-13 14:44:13.249582+00
f460430f-d842-40a4-8712-293ecb80546d	PMTCT	\N	t	2025-11-13 14:46:20.876326+00	2025-11-13 14:46:20.876326+00
4c58cd90-41dd-4017-900b-014e2e83fbeb	M&A	\N	t	2025-11-13 15:11:15.839644+00	2025-11-13 15:11:15.839644+00
d4be1c0a-e79b-473a-bb51-54080880b04e	C&T	\N	t	2025-11-13 15:11:38.767135+00	2025-11-13 15:11:38.767135+00
05f95a39-f726-499c-94e6-1ff3f3028113	C&T Pediatria	\N	t	2025-10-31 10:20:22.933536+00	2025-11-13 15:13:08.839217+00
f9ba8856-f57f-43e7-8755-517bd060c18c	Clínica da UEM	\N	t	2025-11-18 07:57:45.143847+00	2025-11-18 07:57:45.143847+00
4dde77b4-7cdf-44d9-a438-25c45b8be9ed	CACUM	\N	t	2025-11-18 09:35:37.166667+00	2025-11-18 09:35:37.166667+00
\.


--
-- Data for Name: settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.settings (id, high_balance_threshold, leave_year_start, notify_pending, notify_upcoming, updated_at) FROM stdin;
1	15	\N	f	f	2025-11-03 12:42:24.419656+00
\.


--
-- Data for Name: unidade_sanitaria; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.unidade_sanitaria (id, provincia_id, distrito_id, nome, is_active, created_at, updated_at) FROM stdin;
2	2	2	CS 1 de Junho	t	2025-10-28 14:30:06.659649+00	2025-10-28 14:30:06.659649+00
6	2	2	CS de Pescadores	t	2025-10-29 07:51:16.584883+00	2025-10-29 07:51:16.584883+00
7	2	2	CS Mavalane	t	2025-10-29 07:51:32.192244+00	2025-10-29 07:51:32.192244+00
9	2	10	CS Polana Cimento	t	2025-10-29 08:02:22.348412+00	2025-10-29 08:02:22.348412+00
13	2	10	Hospital Central de Maputo - Pediatria	t	2025-10-29 08:03:13.387932+00	2025-10-29 08:03:13.387932+00
14	2	2	Hospital de Dia do Mavalane	t	2025-10-29 08:03:39.481608+00	2025-10-29 08:03:39.481608+00
16	2	8	CS 1 de Maio	t	2025-10-29 08:04:46.983036+00	2025-10-29 08:04:46.983036+00
17	2	8	CS Polana Canico	t	2025-10-29 08:04:59.120958+00	2025-10-29 08:04:59.120958+00
18	2	5	CS de Inhaca	t	2025-10-29 08:05:24.79515+00	2025-10-29 08:05:24.79515+00
12	2	10	CS de Alto Mae	t	2025-10-29 08:02:55.615949+00	2025-10-29 08:05:33.74036+00
3	2	2	CS de Albasine	t	2025-10-29 07:50:14.748258+00	2025-10-29 08:05:40.096969+00
10	2	10	CS de Malhangalene	t	2025-10-29 08:02:33.257364+00	2025-10-29 08:05:46.446503+00
11	2	10	CS de Maxaquene	t	2025-10-29 08:02:40.74736+00	2025-10-29 08:05:51.190044+00
8	2	10	CS de Porto	t	2025-10-29 08:02:09.767562+00	2025-10-29 08:05:56.684186+00
4	2	2	CS de Romao	t	2025-10-29 07:50:49.466662+00	2025-10-29 08:06:04.242013+00
5	2	2	CS de Hulene	t	2025-10-29 07:50:58.083231+00	2025-10-29 08:06:12.706784+00
19	2	9	CS de Bagamoio	t	2025-10-29 08:06:38.09062+00	2025-10-29 08:06:38.09062+00
20	2	9	Hospital Psiquiatrico de Infulene  - HPI	t	2025-10-29 08:06:53.882739+00	2025-10-29 08:06:53.882739+00
22	2	9	CS de Inhagoia	t	2025-10-29 08:07:16.561255+00	2025-10-29 08:07:16.561255+00
23	2	9	CS de Magoanine A	t	2025-10-29 08:07:27.24396+00	2025-10-29 08:07:27.24396+00
24	2	9	CS de Zimpeto	t	2025-10-29 08:07:39.696063+00	2025-10-29 08:07:39.696063+00
26	2	4	CS de Incassane	t	2025-10-29 08:08:21.439595+00	2025-10-29 08:08:21.439595+00
28	2	6	CS de Jose Macamo	t	2025-10-29 08:09:10.235367+00	2025-10-29 08:09:10.235367+00
29	2	6	CS de Xipamanine	t	2025-10-29 08:09:18.67537+00	2025-10-29 08:09:18.67537+00
30	2	6	CS de Chamanculo	t	2025-10-29 08:09:28.185292+00	2025-10-29 08:09:28.185292+00
25	2	4	CS de Catembe	t	2025-10-29 08:07:59.567151+00	2025-10-29 08:09:34.011076+00
1	1	1	Unidade Sanitaria Generica	t	2025-10-28 14:15:34.240896+00	2025-11-03 08:04:11.945607+00
27	2	6	Hospital de Dia do Jose Macamo	t	2025-10-29 08:08:55.505963+00	2025-11-03 08:43:53.383703+00
21	2	9	CS  Magoanine Tendas	t	2025-10-29 08:07:08.557513+00	2025-11-03 09:33:08.95328+00
31	2	2	Distrito de KaMavota	t	2025-11-18 07:59:25.733001+00	2025-11-18 07:59:25.733001+00
32	2	8	Distrito de KaMaxakeni	t	2025-11-18 07:59:35.690714+00	2025-11-18 07:59:35.690714+00
33	2	10	Distrito de KaMpfumo	t	2025-11-18 07:59:43.441687+00	2025-11-18 07:59:43.441687+00
34	2	9	Distrito de KaMubukwana	t	2025-11-18 07:59:52.194366+00	2025-11-18 07:59:52.194366+00
35	2	6	Distrito de Nlhamankulu	t	2025-11-18 08:00:00.225022+00	2025-11-18 08:00:00.225022+00
36	2	10	Hospital Central de Maputo	t	2025-11-18 08:01:15.351044+00	2025-11-18 08:01:15.351044+00
37	2	6	Hospital Geral Chamanculo	t	2025-11-18 08:02:50.891327+00	2025-11-18 08:02:50.891327+00
38	2	8	Clínica da UEM	t	2025-11-18 08:16:03.534405+00	2025-11-18 08:16:03.534405+00
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, worker_id, email, display_name, role, status, notes, created_at, updated_at) FROM stdin;
dddddddd-dddd-dddd-dddd-dddddddddddd	aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa	agnaldosamuel@ccsaude.org.mz	Agnaldo Samuel	ADMIN	active	\N	2025-10-22 14:15:08.805724+00	2025-10-22 14:15:08.805724+00
eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee	bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb	saluamamade@ccsaude.org.mz	Salua Mamade	RH	active	\N	2025-10-22 14:15:08.805724+00	2025-10-22 14:15:08.805724+00
ffffffff-ffff-ffff-ffff-ffffffffffff	cccccccc-cccc-cccc-cccc-cccccccccccc	arlindachitlango@ccsaude.org.mz	Arlinda Chitlango	RH	active	\N	2025-10-22 14:15:08.805724+00	2025-10-22 14:15:08.805724+00
0ef0d4a1-7e8a-44b1-9e56-c3e27831d213	161fb8a7-2530-4881-bbf0-bf59eb899357	generico@ccsaude.org.mz	Trabalhador Generico	RH	active	\N	2025-11-03 09:55:46.051+00	2025-11-03 09:55:48.307+00
55555555-5555-5555-5555-555555555555	\N	supervisor@sts.org	Supervisor Geral	SUPERVISOR	active	\N	2025-10-22 10:39:25.280189+00	2025-11-13 14:17:19.216536+00
\.


--
-- Data for Name: vacation_request_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vacation_request_history (id, vacation_request_id, action, details, performed_by, created_at) FROM stdin;
f1320ba2-ce7e-4d09-909c-20970a3c7e52	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	created	Pedido de 2025-11-28 a 2025-12-05 (6 dia(s) útil/eis, 0 feriado(s), 2 fim de semana em 8 dia(s) no total).	dddddddd-dddd-dddd-dddd-dddddddddddd	2025-11-18 15:10:05.657421+00
2af0fc54-161b-49a5-8cbf-291f159da555	aa298b82-ab34-48cc-b08e-59bf27cdf3a9	approved	Pedido aprovado com 6 dia(s) útil/eis descontado(s) do saldo.	dddddddd-dddd-dddd-dddd-dddddddddddd	2025-11-18 15:10:14.442078+00
\.


--
-- Data for Name: vacation_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vacation_requests (id, worker_id, start_date, end_date, status, approver_id, notes, rejection_reason, cancel_reason, created_at, updated_at, requested_by, business_days, approved_at, rejected_at, cancelled_at, holiday_days, weekend_days) FROM stdin;
aa298b82-ab34-48cc-b08e-59bf27cdf3a9	dbbc2b71-dee8-4f7b-8f3e-df6f380048b9	2025-11-28	2025-12-05	approved	dddddddd-dddd-dddd-dddd-dddddddddddd	Teste Ferias	\N	\N	2025-11-18 15:10:05.631024+00	2025-11-18 15:10:14.413457+00	dddddddd-dddd-dddd-dddd-dddddddddddd	6	2025-11-18 15:10:14.413457+00	\N	\N	0	2
\.


--
-- Data for Name: workers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workers (id, full_name, sector_id, "position", vacation_balance, supervisor_id, status, created_at, updated_at, health_unit_id) FROM stdin;
161fb8a7-2530-4881-bbf0-bf59eb899357	Trabalhador Generico	088c2fa4-a914-4d24-a874-5c94e638c2c3	Generico	0.00	\N	active	2025-11-03 09:51:06.141+00	2025-11-03 09:51:09.067+00	1
aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa	Agnaldo Samuel	11111111-1111-1111-1111-111111111111	Administrador de Sistemas	0.00	aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa	active	2025-10-22 14:15:08.789801+00	2025-11-13 14:23:05.673935+00	1
bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb	Salua Mamade	11111111-1111-1111-1111-111111111111	Especialista de RH	0.00	aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa	active	2025-10-22 14:15:08.789801+00	2025-11-13 14:23:05.673935+00	1
cccccccc-cccc-cccc-cccc-cccccccccccc	Arlinda Chitlango	11111111-1111-1111-1111-111111111111	Gestora de Recursos Humanos	0.00	aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa	active	2025-10-22 14:15:08.789801+00	2025-11-13 14:23:05.673935+00	1
5ab5f7d8-6dd8-4c07-b487-fa0eea87e07f	Eugenia  SalvadorTamele	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
e62c959e-db66-4dcd-a28b-1724cbda3858	Maria Armando Mauai Cherindza	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
bc9a009c-3d78-4340-a8d6-9fda63232909	Isabel Almeida Changula	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	18
9cdc9c9c-4f0d-4c21-b726-ab832fc1da9a	Elisa Jeremias De Sousa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
d9b1d9aa-91f6-4f42-8b14-fb2b5cbc4b52	Nelton Luis Da Silva	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
aad13c77-5635-4108-8986-47bb0f885857	Ligia Marta Cabral Munguambe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
af0c35ea-5751-45a3-bbb6-dd45878381f5	Nelio Pedro Cuambe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
c04059a5-9f65-4372-bd35-0823bebfb86b	Dulce Zacarias Massingue	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
3c817e59-a019-4857-aa5b-3b3fb60ef4ca	Alda Joaquim Machaieie	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
86a063a8-38b4-4f5f-bcba-f25018a5aa8f	Acurcia Antonio Alexandre Manhique	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
5274c3c7-4b7a-46fc-be83-551912415d5b	Edma Rui Faquir	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
6cf992e0-5031-488f-b596-8cad2d8ba26c	Elsa  Jose Vilanculos	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
76c09e23-7870-4ac2-8fc1-ac8d0452dc58	Safina Santos Suto	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
de7dc0d4-93df-4290-806f-43d4ee134ae3	Beatriz Jossar	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
9130bd95-3e8c-4d33-84df-68114d21679c	Ivone Janete Utae	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
82d3dd8f-99fa-4acb-ad28-ea70f953279a	Nelia Elisa Langa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
ae1ff1bc-ca86-4ca6-ad17-66b91e4af2ec	Arciana Beatriz	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
a8249e50-c26b-4983-88b9-87f0f9738cf1	Crestina Mario Mavie	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
863e18e2-5317-411a-9543-47be63a70133	Junior Losombo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
d9d84b0e-2d85-4076-b433-9014bf00dfcc	Olinda Armando Xerinda	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
6bd5bb19-a819-4dc6-ba33-590d8f1ccb92	Rita Vicente Cossa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
3bee7781-ccd1-4572-a258-65611d9955fc	Marta Maria Antonio  Zucule	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
c3ab5d0b-9e01-42cb-a7f3-8b16ea3bb113	Carmozina Justino Mulhanga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	21
d7c3b041-598e-48a9-ab60-168782b50a63	Gledcia Mendes	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	21
f45e6d90-af39-4ebd-8a42-d7e776e285a0	Joilton Jorge Halafo	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	21
35a0b865-db3c-42cb-975a-d049262be8c5	Hussene Chimbuine	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
d7342646-e123-4cf5-99a1-4369431fa5d2	Balbina Jose Castelo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
7d349e94-ac21-48f5-bb8f-737af1b27516	Felizarda Adelio Gregorio Manguana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
86a1dcaf-50da-458a-b8d8-9d376178d83a	Katia Maripa Augusto Bapiro	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
d7e23d12-a448-4e5d-b736-c6473faff815	Katia Maria William Miambo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
3e930fc4-5fb6-4d49-95dd-91405049113b	Afonso Meldina Valoi	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
a71b7597-9d7e-446e-a5a5-657c36181c9b	Arminda Felipe Victorino  Bule	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
1160ad6b-4497-4aac-bcff-6e0daef3bb51	Joaquim Emiliano Braga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
bcafa9a6-8c58-4c80-a454-69913ce805a1	Isaltina  Ricardito Carlos Albino	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
a80d56d7-f2b7-45f1-abb6-6622dbc295c8	Pedro Dinis	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
fd7cdcb1-0f9d-44ef-88fc-3be0844d76a3	Jonas Julio Langa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
0dfa1945-3231-4b1a-bad2-2f96b0bb81ec	Argentina Daniel Langa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
1da1ffab-b433-416b-b16a-580039d3ee5f	Laura  Constancia Luana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
dc3468a5-b435-4f1a-910b-e303858fbe12	Maria das Dores Agostinho Pambene	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
214868bb-23dd-48ef-8cad-d5fd11f06ec3	Saquina Satar Jone	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
9e0a21e9-0f3a-4f24-b85f-6fcbdf5ab7c4	Celestino Simao Nhantumbo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	25
3a95b9a9-4174-4ce1-a0c1-6dca00993261	Joana Leonardo Cumbane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	25
b7834b45-f45b-4648-b7ec-cdf84f236f49	Ruda Elizabeth Isaac Macuiane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	25
49f90408-606f-4690-abc7-03cf9de3dc31	Salina Andre Pfumo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	25
04dd76e5-bc1c-4ea8-ab3c-21c53e17f1b1	Higino Aurelio Manuel	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	25
44cb38b9-fc74-4b04-a21e-a38b57967942	Anacleta Abilio Chambule	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
07f133e4-e915-44b7-bf49-dd4f1afd0521	Celeste das Dores Matine	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
3c603a2c-6ad6-4f59-8679-34f5b87ebd18	Marta Pedro Taero Jone	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
64b149e0-64aa-43ab-bac4-ebc3cae98179	Olinda Nhamatelane Chimbuinhe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
a3034f78-1631-49a5-8c5e-eef848323951	Boris Belicio Mbié	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
2ae930dc-83c7-4280-bcac-cbacabcd8571	Dercia Nelita Suete	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
8b4a1a85-90d2-470c-b550-d2807832c9bc	Riqueia Siquela	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
c537eaec-7dd3-4ddc-9467-23005f5bd63f	Celma Eduardo Melembe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	5
cf9dc8e5-332a-40ca-866f-541662e5f88d	Emilia Muchanga  Escrivao	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	5
f3efeb68-dfa7-4d15-a0ab-da24aac14e1e	Nelson Romao Cumbe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	5
8a0d2fa8-0025-4573-8ed7-62d2971649a2	Samuel Armando Samajo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	5
5c04a964-e167-4a6e-a378-7f6709c73d41	Sonia Domingos Macamo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	5
bf996aaf-85c4-4ee3-9511-586dffc33c70	Generica Claudia Idalina	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	26
4eb49513-a6f4-4f6a-986d-0f868e787616	Wique Antonio Marrime	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	26
10e765e3-56da-4f8e-8ba6-5adce793f2fe	Sheila Josè Cossa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	26
f204816f-a0d6-4840-94df-e6a5686e7e04	Graca Eduardo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	26
f389f491-d318-4ff2-89cb-d5e3c5e4983a	Nercia Raquel	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	22
d9d752ee-6d14-40d6-afb4-0fee6ab63acf	Yolanda Zaqueu Bene	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	22
a8847c55-eebe-4ef9-ad5c-d1b9c8fd5168	Firosa Augusto Nhate	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	22
fdbc81e1-32ca-4ea3-a8a9-045c66a74689	Albertina Ricardo Nataniel Nhanombe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	22
b66aa9de-027f-4849-9ebb-8baa48830b80	Silvia da Pascoa Guidemane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
1e2e0833-e65a-49af-b905-eaf1e2e2bf7a	Amaral Manuel Ginge	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
aed55114-ea0c-4ded-876a-2c699b5b6c3d	Milton Camacho Muvela	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
c08c9ff5-a844-48f3-8fbf-8ee898d9b8d1	Maria Lucia Mungoi	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
2408f59f-0970-4452-8b3b-903c3f90ce79	Naleid Nelson Gune	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
1642dcd0-11b3-47e0-add8-26e7b52b2ee3	Ana Rui Furquia	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
c1cc822e-0436-479a-ba31-23d315546777	Leonardo Samuel  Chicoloa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
baa35eda-8d4b-4800-9766-6008403654aa	Atanasio Victor Guerra Jordao	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
e32425f4-39fa-48cd-a3b5-735b83b3f6f2	Vanio Milagre Francisco Chambisso	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
d855e638-5eaf-45d9-86b8-d57e59791325	Cleide Carlota Almeira	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
12126945-8863-4e18-8eea-2bccb7fc0a37	Mequelina Helena Chirrime	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
f0d62847-e17f-4d67-b4fb-108bd07d2b38	Nilsa Rosita Bila	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
2ae73482-1c89-4bd7-aaec-e8decd308857	Argentina Abilio Antonio Artur	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselhero comunitario	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
e7f2fb5e-c71c-4718-af17-89157e1deaf7	Alcinda Rafael  Marrengula	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	10
a3e7ee54-b395-4117-8e9e-38d249fcf599	Alfredo Miguel Jeneral	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
da0f53cb-89fc-49fe-a48a-9466ec0dcf78	Anguista Felipe Sousa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
52b50fcc-ff70-4d14-ba67-5a10b392317b	Eunice Saide Salimo Aiuba Banze	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
58dec948-d56e-4fb3-87a5-8679d29d435e	Rafael Alda Mutuque	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
5502e15c-6b0f-4206-a086-2d6ec153b1dd	Gina Ivone Matebule Ouana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
a4b459c7-8910-43ef-abe1-1da4fee53eeb	Adelina Carlos Bambamba	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
bfcef4b7-6c8e-4dba-b5ef-1a39beda7332	Ana Vasco	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
491fa7ee-e7da-4e86-ad1a-002fad00a814	Mario Jacinto Mario	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
d67d45b1-dcd0-41f6-81a0-c2ef7c0872ff	Erca Telma Miguel Nhane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	11
5d187a11-23ef-4213-9e90-6554496b4251	Pedro Alberto Cumbula	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	11
e293902f-c4d7-49c0-8057-de08417e5497	Sheila Edite Marrengula	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	11
1b420d21-24c0-4a6a-b274-e3cdab833155	Bernardo Francisco Cangela	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	11
bf8417f1-11c3-44db-b373-5a905087780a	Dionisio Mahumane	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	11
82579a96-d4ad-477e-9460-fad11eb73da5	Celeste Helena Bule	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
4e3a78f6-8977-4858-a1ff-9236f9d4a851	Ivandra Dudaina Sergio Chitlango	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
ac5e7756-0b74-4157-95f3-6c4465504fc7	Teresa Augusto Nhantumbo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
4f75fdcb-08a2-42ab-bcaa-a154aca5b901	Marcia Almeida Zavale	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	9
0e74d39a-5712-4a52-8ddf-342a9311ff8a	Amina Almeida Joaquim Tembe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
5c39ddf3-17c9-4920-8925-ad69b3a10349	Catia Ismael Rungo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
6ca58990-b6f0-4246-a320-4a262010df71	Silvia  Daniel Duvane	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
63087864-f49c-4764-9770-3205acf21187	Dírcia Carlos Chibale	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
c2ca5449-35b6-4398-ae4f-4053eead1aff	Ester Lourenço Cuna	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
f6462eaa-9d13-4ee2-a870-b8f0743a34d5	Joao António Danga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
cb0a7b56-8b86-4620-95cc-bc8fd86d272e	Helga  Mafalda  Nhantumbo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
b51f481a-fd12-4cc7-a685-98ed4e952f75	Heriqueta Feranado  Sabão	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
f2340d88-fc7d-490f-a5ad-e88339f0dd6a	Celestina Hortencia Isac Langa da Silva	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
620053cf-6de9-4d9b-bb15-c15695382b91	Anatercia Daniel Manhique	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
7b8a3c07-98ad-439a-a78b-f52d266c873d	Sofia Linda Massango	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
22e35c2c-3ce1-4ecc-bdb1-c9be1e9468b8	Carolina Arcanjo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
9f9011aa-0005-4ac6-968e-7ec02eea8351	Luisa  Carlos Tembe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
a8ec017a-066e-40fb-a668-653c6cbc5148	Ortencia Juramento Mufume	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
0bb1e2c8-038d-4c28-9c9b-d940daa486d3	Juliana Judas Sibinde	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
c0bcc031-db38-4c83-a618-ecd15f910166	Virginia Tomas Massinga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
bf859ae4-5d1b-4b57-82ca-a653b8f01f23	Luis Micas de Alcantara Mazive	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	24
3561c521-e9f7-4f90-838c-0985a9e2fef1	Maria Americo Parruque	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
caaa7eff-f6bb-4c57-861c-5d68d1aa2dbb	Antonio Cabaco Bila	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
284e6463-6005-4086-9e73-bc1d410d84ed	Arcenia Amelia Zita	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
b1dafa34-3107-455e-9354-b824214a481c	Fatima Carlos Sitoe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
25c3b0ea-f70a-46e8-bb03-e8b0f070a2c0	Carlota Sheila Xavier Manjate	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
c817d7dd-fbe2-4966-8a25-c3a9dc0966ab	Vicente Victor Manuel Cumbana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
d0ca95fc-1403-4797-82a3-c44e3961a88c	Lindinalva Federico Goetsa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
8add4974-54bd-4c78-a2c6-7f50852b3676	Cecila Faustino Nube	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
2e148c04-af09-4a43-81c0-ad5346c91e97	Esmenia Clotilde	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	12
5d0fd9ca-0a79-415e-a067-8e06bd67bbbe	Berta Francisco Mate	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
bf9e6867-434a-4160-b148-877915a1e5b9	Lourena Valentim Sitoe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
cc3109ac-61f9-4c23-81a6-b714f532fc18	Catarina Pedro Nhate	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	8
7ff80778-719b-43fe-a537-58067a69a7fc	Rui Faustino Nube	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	8
0bd4cebc-e519-4eca-9940-e2c158e03e35	Eunicia Manuel	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	8
6f18d953-858a-4a46-8400-ca4dda055bff	Diolinda Manuel Salourenço	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	8
f49a2a9e-bdd3-48ab-930d-2dd4d4b28757	Clemencia Francisco Massango	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	4
30c7645f-aaa8-4fbc-9883-00fe3028c607	Heidy Luisa Valdimiro Banbo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	4
d1ec21b8-0280-4de1-9efd-1ba2fc9646c7	Milagroso Contente Machava	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	4
20a81854-2199-4a86-b9b6-cd6895ac56b1	Quitéria Geraldo Tumbo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	4
54ca91f4-0ad8-4c83-8528-dbaf64358629	Adelia Felisberto Zora	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
f6bf0f6a-1e94-434e-a41d-1fd6974f60cd	Rauia Daud Cassamo Chitara	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
43fa2d3c-c5fc-4b67-b7a4-b1b773e48059	Isabel Pedro Cuambe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	22
bd1729c9-9307-4122-a461-239ecd927209	Afonso Joaquim Chabana Junior	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
26d1f603-cc59-4168-bc17-dc9c6858e9c0	Imelda Carlos Massingue	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
eb7cbd0e-93b3-4c9a-b5e1-525d5072303c	Laurinda Alberto Moiane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
0cd72247-09d6-4264-9443-b6bdaec38f40	Tarcilia Francisco Melembe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
50383064-9f68-4ca2-ae55-93e8fc6c5fe0	Berta Cristina Lombole	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	21
c9fb8922-a5c8-4be6-b384-77c9d8f3344b	Celisia Camila Cossa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	21
d9ff5f72-87a4-41bc-b0d2-dd86e22ee3de	Benedita Ubisse	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	21
b53fd5c2-f189-47bb-b08e-e02653a46fc2	Lana Pinto da Costa	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	7
d8d6bdbb-e13c-463b-9837-8e194db9012e	Ester José Mauai Chongo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
8b72d09e-376c-4e1d-b5c3-03307fd48a0e	Catia Madau Da Trindade Massinga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
50987ae7-752a-4c5f-a1df-1cb7ead58ce4	Acacio Jossias Mambo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
8aa0ae43-ebe7-4042-9e33-a29465a283ce	Victor Carlos Mondlane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
14951751-61a9-4d39-8400-c700fef5d534	Yuri Albino Joao Alfaiate	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	9
a331a734-f945-4668-b742-153e13ffb885	Benilde Amade	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	9
143feed1-bbc0-4699-a2ff-8f302ee42cce	Nilza Lucia Elias	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
223c48a9-ca55-4085-9cfe-e9e1fb6918a2	Renata Frederico Sumbane	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	2
fb1a480a-cae4-41d5-ac9d-07909d2ab581	Bruno Alberto Matavele	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
d131b967-7ec5-4a0b-86e8-1ff5a0a58dd2	Cecilia Isabel Joaquim Zimba	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	3
33d3507a-e33b-40b1-8b76-0b0f25534d9b	Judite Tinga Nhaliginga	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
0f63ea89-2e0e-4a85-bd1a-6ab53e5b77f1	Alice  virgilio Mangue	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	30
c7633f22-0c68-43fc-80f2-d5db4d70e58a	Migueis Bernardo João Perreira	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	5
185918d3-0892-4680-862e-7e2c413c6313	Aida Fernando Nhandimo	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	26
e1be2f56-bcaa-4c91-82ba-5a9f8a195e5e	Nilza Clara Francisco Bucar  Guilherme	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	22
8ac12c4a-41db-4135-9fe7-63fd357b2a85	Cesar Bila Junior	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	28
23953a59-e2fa-49af-bab3-0616fb9a2222	Valdo Gomes	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	23
72a4ca84-42e8-4414-b8ea-86829270373a	Joana Inacio Mutisse Alfai	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	7
671a7cb4-44af-40a6-b8d7-e74e0902716e	Ercilia  Miambo	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
8ef5b0da-bc1d-4f04-8804-4702c152d68d	Mudumani Estel Candido Zandamela	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	8
be855dbf-836c-4747-b460-cd992e470d50	Asmi Antonio Rogerio	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	4
a13f71a9-cefa-478e-9b8d-261082708d34	Rafael Pedro Cuambe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	38
282e6f2f-6815-4cb6-864a-b2286c1a34e2	Laura Macave	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – CCS/PAV	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	16
6a029de0-cab2-4f21-a204-e82ae6d9e9ce	Teila Jaime Elias Chirindza	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	19
a4030653-60d2-4bce-8231-5dd18cc751f7	Suzana Alberto  Chirindza	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	25
bcecaf02-20b0-4854-8e06-6865043d7ba6	Nicole Macobole	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	11
6ed9c872-124b-4249-9092-a085cdea0ac5	Aida Matusse	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	6
7bb083be-1eb6-42c7-9748-aded7a1da8eb	Nadia Maria Jacinto Mondlane	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	29
9ebca2cd-e23b-41f1-801b-e287f9573cbc	Victoria Sheila Ernesto Bene	ac775add-19ff-4400-a7bd-f855338fcfe8	Supervisor Distrital	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	31
71c64fe9-0b51-42ed-81a5-f512cce4842e	Domingas Inguane	ac775add-19ff-4400-a7bd-f855338fcfe8	Supervisor Distrital	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	32
dc368085-4aa3-4e37-bf93-2b219f86851c	Ali Manhiça	ac775add-19ff-4400-a7bd-f855338fcfe8	Supervisor Distrital	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	33
fd76ba01-4ca8-48b5-a4c4-36c5b446026a	Aparicio Luis Matsinhe	ac775add-19ff-4400-a7bd-f855338fcfe8	Supervisor Distrital	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	34
4665076f-02e3-4b82-afdf-f06e50e66637	Domingos Virgilio Monjane	ac775add-19ff-4400-a7bd-f855338fcfe8	Supervisor Distrital	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	35
527ae22a-e29e-4270-8588-dbaf962b2ea8	Ateleja Januario Senga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
fa78cdcc-5f22-431f-8bdd-c72430ac16c6	Zainucha Ana Samuel Rututo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
abfd1a55-71d4-4c8a-ad51-536e75546ea9	Luisa das Dores Henriques	ac775add-19ff-4400-a7bd-f855338fcfe8	Gestor de Casos	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	17
344f9e69-521d-42a6-8478-f90b8acdc84b	Anizia Antonio Muianga	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
f0ba9628-66e4-4c2d-a790-86d971a89daa	Vergolino Farida Machaieie	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
7a833473-8eb0-43fa-af65-50f6c4c0d106	Berta Joaquim Bila	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
9588daa0-351a-4254-81da-acc8523ff0c8	Shelsea Virginia Real Macamo	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
53eb7f1c-db8b-4e95-aee8-4fc2984ed386	Sandra  Cecilia Cuambe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Pediatrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
5d0c14ef-3576-483c-b573-e2fdcdcf257e	Cacilda Odete João Chirindja	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Pediatrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
db428b09-34b3-4f94-a6cd-a2c145941b77	Flavia de Fatima Dionois	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria Pediatrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
c1198b47-bf68-4066-97c1-7a6271c2dd94	Assane Afonso Cristovao	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS - Enfermaria Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
d73a1a6f-223c-497d-9de3-6bdd58c65e18	Lidia Cuambe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS - Enfermaria Adulto	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
36f3d053-c0ba-41e1-97b1-84fe659ecf6a	Neuzia Isabel Paruque	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Pediátrico	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
73500244-332d-42c9-9956-9294192d9e09	Carolina Abreu Mastinhe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
25c0e838-a3e1-47b3-b9f7-773dc323e708	Catarina Joao Sabao	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
e142938a-758d-4a24-b720-69f099ebed83	Clemencia Dulce Sigauque	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
9db5a7c4-1c07-47dd-9960-1f693013e667	Julia Matias Artur Cocho	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	36
6091780c-2f36-4759-87ca-c60a614ae257	Esperança Raul Maculuve	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	37
2bef7352-9e95-4542-a8bd-3f0ed1e10af6	Regina Paulino Cumbe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	37
9693f393-d7e5-4ac3-a196-bae361a7aa14	Fátima Deolinda Chirrime	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
1444b21f-2751-4b2d-8cab-20793d570cdd	Melanie Sergio Manjate	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS - Enfermaria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
2b431a75-0b54-47c8-a5b0-cff50187de9b	Emilia Couana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Consulta Externa	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
e112294d-1456-4969-9d9e-b9f7cc59cf3c	Arsenia Cecilia Jeremias Muculuve	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
f6752e35-e372-44e8-980c-e222c1caadd1	Celeste João Cumbana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheira de ATS - Enfermaria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
36a184f6-ecc7-4ba6-ad32-6cd299613e35	Elina da Conceição  Faruque	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
44e7bdaa-0a41-468f-9544-2fc0bd9f786b	Fatima Necas Mahumana	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	27
cf44cadc-06d5-415a-82c3-0bc64816befb	René Xavier Nguenha	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
a72bba01-525a-4bda-930b-64b2186c40fe	Milvia Horacio Vilanculos	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
cfb20e41-bbc6-4cad-b995-50ac957f3239	Gledes Carlitos Matsinhe	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
b7955a71-1b44-442c-a231-a2800aa81df4	Laurina Mosse	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS – Banco de Socorro	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	14
44dd3c09-3f22-4014-948f-f848c0fcc776	Ana Maria Macuacua	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS - Enfermaria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	20
650ed0ea-367e-464f-860f-5fdfa6a7aed4	Angelina Amelia	ac775add-19ff-4400-a7bd-f855338fcfe8	Conselheiro de ATS -VCT	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 08:16:15.238929+00	2025-11-18 08:16:15.238929+00	20
b3886854-6503-4edf-9346-9d7b556ddc0a	Cecília Joaquim Chissano Mateve	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	2
5fdf8a9e-7356-467b-a6a5-a136d4b73692	Beatriz Jacinto Moiane	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	16
19d4fd60-93cd-4fb6-af3d-b33dc72df9d0	Aida Antonio Nhambe	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	12
92239b8d-d52d-4f66-bf63-57ce4ededb67	Catarina Mahumane Ngulela	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	19
dfaf04ee-550e-4fc0-8178-ab07903fb230	Suzana Israel Machava	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	19
03268ccf-977b-4904-a505-d57b38900873	Maria Castigo Tamele (TBD)	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	25
a50a3080-72d0-45e4-a582-0febfe4e99b9	Júlia Sara David Matola	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	30
5f70e4bd-5d0e-464a-8d5c-660209c0cc23	Ezalina Nancy João Jossaia Augusto	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	5
78ed0137-316f-4287-94ae-075d03e718f6	Maria Fernanda Zaia	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	22
b928446c-a610-4d50-be35-f32cc2575818	Sonia Diquissone Malenda	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	18
56346716-c406-416e-8211-daa358924b15	Vanessa Ivone Horacio Munguambe	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	28
c4fa25ed-9803-44d3-b048-9590b72412a1	Natercia Feliciano Ndove	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	21
ca6b222c-15fc-45b7-b5cb-c3195a981aa8	Júlia Fernando Simango	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	23
f163de52-88b8-4a03-92bb-326971dc4354	Fláusia da Graça Cossa	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	10
e90a0e33-4308-440c-b2cf-bd40a2d57668	Paulina Fernando Sitoe	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	7
1e416bd0-01be-4d04-948c-72321aa308e8	Matilde Estela Jacinto Paulo Nhampule	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	9
63759fa2-b8f8-4ef9-a29b-6cf5ff0d7afd	Zenalda Pedro Langa	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	8
5f36df28-691a-42e7-b5f0-4e802c524b46	Isabel Argentina Vilanculos	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	4
5e724855-4390-4609-b854-bc9b142b0b74	Heliana dos Santos Damas	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	29
71b15132-ad0a-4197-ae2b-15f9de759829	Aliya Ana Banze	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	3
ec6c9cce-5ab3-4ea0-bdba-d9d06a159e04	Angélica Elias João	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	30
0721515a-de15-4cb2-85a8-ffca87a10559	Carolina Jorge Mandlate	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	26
44824bbf-acae-4e7b-8b51-2f6319d7b104	Cláudia Joaquim Da Conceição José Nhantumbo	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	24
e86582ca-e83a-4742-a16f-51cb6b8b8ab0	Cleide Managru Mutemba	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	24
d30db81c-5199-4753-b2b3-e28afd7e8632	Ecelina Celeste André Gazane	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	12
830d9d0b-cb96-45da-8344-2414a107762a	Eulalia Calisto Chimene	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	2
ebc54556-9bb5-4a8c-ad32-a327c0ad1b97	Irância Fernando Nhaca	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	16
05104a9b-1dfc-4302-a447-e4c6978d506c	Isaura Neves Chambale	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	29
22a08316-2b0e-4627-83da-46106f981e59	Mónica Pedro Mazivile	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	7
ce9f46e1-aabd-4936-82c4-5c47b12e0e39	Raquel Armando Chambe	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	11
3d2ced7a-a65c-40db-99b6-793ae11d94ee	Ruquia Boroane Bachir	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	10
f5f9460a-ac99-4b1b-931d-ba882ca32a5b	Suzana Manuel Cuna	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	6
bbd42215-9a59-4ff5-9056-dc572bc2e74e	Vitória Plastina Manhiça	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	3
8513a8de-668d-4681-a247-eaa044cd580b	Yula Isabel Vuca	f460430f-d842-40a4-8712-293ecb80546d	Conselheira de SMI	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	28
8dfe0e63-e87d-4878-9522-437fbe2884c0	Celeste Isabel Sebastião	f460430f-d842-40a4-8712-293ecb80546d	Supervisora Provinial das MM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	35
51d5563a-c60f-41a9-98d8-d94e7a39de8f	Aquina Francisco Bande	f460430f-d842-40a4-8712-293ecb80546d	Enfermeira do SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	3
fad99da7-5b64-41b7-bc92-d5bbabedfba8	Mirca Cardoso Almeida	f460430f-d842-40a4-8712-293ecb80546d	Enfermeira do SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	2
1473786b-3878-4a94-9dcf-9fd86afdcfdd	Graca Fernando Jaime Rungo	4dde77b4-7cdf-44d9-a438-25c45b8be9ed	Administrativa de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	35
a0768f67-c521-4881-bb96-fb91186ddc63	Marta Lucrencia Olga Machava	4dde77b4-7cdf-44d9-a438-25c45b8be9ed	Administrativa de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	31
3fe4e722-3b4e-4c0b-b7ea-9f4855dbd803	Neidy Joana Buvane Milisse	4dde77b4-7cdf-44d9-a438-25c45b8be9ed	Administrativa de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 09:44:41.816653+00	2025-11-18 09:44:41.816653+00	33
7cb951fb-bfbc-4c57-812b-b7d3e7a58cb0	Etiel Paulo Bau	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	14
93e74a85-858e-4137-89f5-911789f16101	Geny Esmeralda Belarmino Benhe	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
f96716ac-8159-41d7-ae78-911d60fe689f	Alexandre Ricardo Wane	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
e1b6afe9-b810-4b44-91ea-840220662d12	Elnêncio José Mabumda	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
88bdfff9-ecb0-4f78-bbd0-ab0170d3e16d	Catarina Olimpio Manhique	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
c6be1606-a030-4ae9-b2ab-72f022d97ea8	Carmélia Artur Mabunda	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
b5e71a64-c96c-408d-9c03-2619832679e2	Sadamo Guidione Nhatelo	d4be1c0a-e79b-473a-bb51-54080880b04e	STTS AC&T TMG	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
1353d833-3bfd-463f-a6fb-3d5cebbf2931	Amélia Gabriel Muiambo	573b3946-fd09-4eda-acd1-3b98feac05ec	STTS TB DR  Nurses	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
05f11d16-de9e-4421-98de-bea1305cde2e	Jéssica Carlos Macie	573b3946-fd09-4eda-acd1-3b98feac05ec	STTS TB DR  Nurses	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
47eaf9f6-7575-4153-b5dc-ebf4c1786974	Lucia Joao Checo	573b3946-fd09-4eda-acd1-3b98feac05ec	STTS TB DR  Nurses	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
14a1e288-a59b-4f6a-aa93-a53c1e2caedd	Rute Tongasse Mucave	573b3946-fd09-4eda-acd1-3b98feac05ec	STTS TB DR  Nurses	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
7b335285-01ae-48e3-ad3b-3ea7a5a05fb5	Vasco Manuel Macamo (TBD)	573b3946-fd09-4eda-acd1-3b98feac05ec	STTS TB DR  Nurses	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
0861e163-7fcf-48ba-998a-e0815e4ff5af	Augusto Gabriel Massango	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
2643e561-4fc4-4fb7-b4ec-373725698a83	Constancia Chalalane Massuanganhe	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	6
f4b25ffb-d599-4eb3-89e0-8bcd5de8c5ca	Edia Simone Tomas Bila	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
b536ee69-b4a8-4942-be45-79ccd07050c6	Filolipa Jeque Tivane	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
ee06b673-f1ee-4bb4-9b44-f768d5662bb7	Joao Crimildo Guibunda	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
43517bad-1263-454c-80ad-0ea0e38cd750	Julio Andre Zunguene	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
e8f03054-5ba4-44f1-aad1-a1d4d848f9d1	Lortina Vambige Gujamo	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
8f55aea7-fcf1-4176-a014-601a7bc316f1	Luis Antonio Guiamba	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
103c6cbc-d544-4875-b479-cae58613c6e6	Nilza Sara Zunguene	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
fd9be6cd-50a4-4147-94c1-cb3cf6d1130f	Patrícia Joana Álvaro Madivádua	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
9b0aac0c-f5b9-4dec-bc9d-7c0182334f8f	Romão Pascoal Neves	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
2a0211e2-6446-41a4-ac80-2ca6001a8ac6	Vania Juvencio Miambo	573b3946-fd09-4eda-acd1-3b98feac05ec	Conselheiro de TB	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	3
d55f4b36-0b51-4e92-aa1b-600aa29bec38	Neide Ecineta Sidumo	573b3946-fd09-4eda-acd1-3b98feac05ec	TB Administrative	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
3414c43f-c2fd-4a3d-9c66-9970801ab516	Dennis Angelo Carlos Nguenha	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	23
649e67cc-9edb-490b-bf08-ff879f9ffcbf	Vicente Francisco Viano	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
684f8095-43a2-46a0-9e6e-85e4f3e148ec	Antoniette Matilde Guirrugo	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
4e3f4b5e-9212-4e2e-9f82-9d99dcaa26da	Dorvalio Salomao Banze	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
8b4ab84a-2d83-4dee-99b7-d0599e990e32	Maurho da Lagrima Nhico Chongo	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
3ffdbebd-e41b-49ad-86d0-768a0011b4bf	Naftal Angelo Manhique	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
a2615e35-c3d0-4065-97a5-7092198e7ce4	Yara Eunice Tobela	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
c8dbac20-9b11-47f4-a404-bebe66c074a8	Ester Augusto Cuco	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
13e21a1f-f8a2-4a9a-8838-fe1326835e65	Ivan Messias Maraide Sitoe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
82f557af-587f-42ba-92a5-aeadf9cae42a	Yara Artur Madede	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
d12b8686-527b-4eda-9489-316c2d5d7502	Francisco António Matavele	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	3
3ef471bd-949a-4932-b246-525af99a30ba	Jose Matias Nhangongo Tovela	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	3
51bbc2e7-ffc8-4b69-bc1f-aa8ef82dc64f	Luciano Marino Valentim Namizinga	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	3
51635220-f7be-42c6-83eb-7963d2237d9a	Feliciano Ndeve	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
85968590-332d-4980-a751-6d0aa12a5a2d	Florência Miguel Matule	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
bb321e4f-80d1-474f-994c-b171f09cd421	Ivete Domingos Alberto	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
695c05ea-3c6d-4ea8-b8d2-70a39ceb2a23	Sharlene Andre Munenda	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
2672a019-daa8-425b-8077-932c7d90c494	Wilmar Eder da Fonseca Rajab	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
500f54b1-dbfc-4a39-9df2-358bb1e14afd	Egas Crimilda Francisco Valói	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
353e7530-5963-4800-b256-d4f394d23dab	Paulo Jaime Jose	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
cdca813b-126f-483e-b02f-8e87d54bb9e8	Antonio Ernesto Meque	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
a17dd3b0-6f84-4661-8fda-1216d5a87e45	Cristina Ilídio Cuco	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	25
8a8c50f4-979b-45e6-826b-28f4f35d9afc	Sebastião Rodrigues Massita	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	25
b1b38d72-7d47-4f43-ae27-5b2eac3767ba	Carlos Cornelius Jessen da Silva	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
3dcf5e5d-5e04-4030-9136-6e0472a9573c	Cláudio Samuel Mucuba	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
28bf7a2c-5bee-423f-bf2f-8003cd8ffd1c	Dulce Rogerio Momola	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
59d3e72e-df3b-4b0b-b627-534eed8589c3	Orlando Simiao Guambe (TBD)	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
191e943a-8e74-4d84-bfad-be5bae0d90d1	Sandra Amade Chunguane	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
c423c0db-6ec0-4b2e-9481-f72d83235770	Narciso Francisco Quimbine	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	24
6f76f7d6-b171-4db5-b81b-0166539f6b33	Angelina Joao Mavulha	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	5
f0191c66-f09b-49c7-bf7b-60fa3431dd80	João Guilherme Sive	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	5
670207bd-de9f-45ff-bd76-178b996d3c5b	Ricardina Aida Ernesto Rungo	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	26
a43280ad-49b7-46b5-ab12-32c96796b705	Edson Elias Hojuana	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	18
12f91716-6c9d-4476-92f6-885b5f60c223	Sebastião Inácio Dengo Júnior (TBD)	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	22
9822ee08-17f2-4b0e-9549-847cf88caa63	Alice Amália Afonso	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
a73d837b-f561-4773-83c1-e47a37c9f019	Ermelinda Arão Filipe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
264d698d-7dcd-4baf-84c5-e33cf1bc44b9	Fernando Anita Ibraimo	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
e55ae533-e4cf-46d6-a03f-ab61575f82bb	Alexandre Francisco Cumbi	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	23
50fcc29d-f44c-4559-a297-e99a882c7bc3	Celso Hermínio Cossa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	23
b1e5e335-55eb-4cb0-a7cf-bc9072ac6d67	Célia Maria Langa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	21
ffea42bf-4c40-4528-bc20-07873075894e	Elisa Alfredo Moiane	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	21
ce8656e6-f0b4-4f17-93f1-e67ab5f4e141	Oliveira Mangueze Guilovica Junior	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	21
5149cc22-63c9-40ce-b6de-9b453e5abd1b	Fernando Arlindo Mabota	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
a6c319c8-c98e-4e93-91e2-968c8fdc363e	Ivan Tarik Faquir Chicalia (TBD)	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
c4ce58b3-2c49-43af-9939-183510822382	Riyaadh Ismael	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
0e90773c-8ba6-485b-8a03-6a3de9ea2371	Anilta da Daina Jaime Chitlango	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
b36d787d-3c9b-4eae-9af3-f68d06774fbb	Esmeralda Ginoca Macandja Cossa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
0abb1b3a-0d1f-4771-a2a5-c546566752ca	Limácio Raimundo Balate	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
eb3ff876-59ac-4c3e-9618-3c830e2fbe2b	Osias da Conceição Cossa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
e7b22323-e25a-44fb-bbe3-0c2e4ade4e26	Augusto Andre Carlos Lichucha	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
8a4c4a97-281e-44dd-83fd-59f8f9a9eb7d	Edilson Pedro Mandlate	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
f2f073e8-d750-4ac4-90bf-28ae3ec1e7f2	Afrodite Papucides Gouveia	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
eee7088c-c023-4f45-8bc8-232344bc5c92	Ângela Marisa Cristina da Costa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	6
8e135ef0-3f5d-436f-be63-349a021207ad	Domingas Luísa Pedro Bambo	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
c2a06016-9088-4686-b15c-d6f6b84a90dc	Isaías Ruben Munguambe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
c9e9c0e1-4882-4b2c-bb29-1ad43d486d5d	Ismael Nacibo Omar Agy	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
3fae63b3-926c-405b-bd3f-6cf38440b1b4	Nárcia Rafael Uamusse	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
63b9d172-6f17-471a-a4d7-0f59c92e6fa4	Akhim Yitzack Varinde Guly	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	9
38a45d38-98df-4064-b8ea-19f3025d8351	Edson da Leonor Chemane	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	9
4b4bda74-8428-4968-b1f4-740de932c4d1	Eliseu Joaquim Sitoe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	9
94db8f47-7636-4578-8c7c-f1e627a3c3f1	Celia Efigenia António Sambo Linha	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
7af6722f-bebe-4edc-92a0-349a8f965bb7	Eder Mateus Salimo Nalá	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
bd666517-649c-401b-a068-5a26587c5332	Ana Percina Sitoe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	4
7cab8f51-eeb5-4a75-8183-0318dc2194ad	Hortencia da Alda Langa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	4
d904c3a2-66ec-4693-a5c6-ff97729113f5	Anência Marta Antonieta Nhocue	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
926333dd-2f0e-43f3-bf50-dc0b05a851bb	Atalia Manuel Manjate	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
01dbde03-00f4-4c5d-9a2e-4112f4a5ee71	Carmelita Júlio Ngonhamo	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
1eec2f58-916f-4bfd-8473-bcb3232e3e79	Plássido António Jossefa	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
223a2d9b-3b2d-4666-8a33-878c298ecee8	Tiago da Silveira Eusebio Nhavene	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
bc499b4f-92ee-451b-9c08-9f8f7543daed	Anabela Daniel Buque	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	24
5295ae6f-c1b1-4be9-ae10-e76434ced037	Baptista Salvador Tembe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	24
4ffe7e1d-ebdb-4d99-81f1-61c0fb23c2ac	Isilda Esperança João Rafael	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	24
3f5b4686-2f6f-4da4-a973-12f0688c6c09	Impuca Atuala	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	36
216640ed-804c-41ed-8875-f2cef594da3d	Ezequiela Fernandes Ezequiel	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	14
991e5c25-0194-4ef0-bdf3-7dc5b111f164	Fanuel Arao Matsimbe	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	14
b1c9b884-933f-4154-9bb9-0053518cd3fd	Argelio David Pedro	4c58cd90-41dd-4017-900b-014e2e83fbeb	Data Clerck	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	20
4660a39a-e0e7-47f2-bd15-0157aab70805	Jéssica Orlando Mondlane	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	25
4173f5fc-c347-4396-b397-b04e57450882	Telcia Afonso Mucavele	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	25
b9ecca77-9851-435d-80e3-e644b3a97eb8	Alzira da Conceicao Dias	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
77093b09-6781-4fd2-af96-7bbfbf50ea2e	Quieto Antonio Vilanculo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
d85d5587-0004-4973-8cab-2433a7c150bf	Alberto Júlio Joaquim Sitoe	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
40ed5fe3-4f03-4774-9763-b3453f2d36c5	Arao Eduardo Maxlhuza	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	2
7010f69e-27e9-46dd-85c2-697a6eaa2375	Zélio Felisberto Fondo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	3
bf7d3b6d-3297-41a4-9504-d3301d44d8ba	Gilda Alfredo Sitole	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
2a148f6e-2059-4eea-9516-c2ea27306671	Laura Felício Dias	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
a587eb1d-21ba-4e4c-bcc2-cd0a9ab367eb	Sandile Macitela Macie	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
da138de5-2dba-4dc9-b367-e19e28a4903c	Célia Iva Augusto Cuhoco	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	25
b2b6a2d1-d32b-4e27-80a7-9e949a63a2e9	Monólia Abrão Saguar	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
a1677a25-9472-4a17-b4af-ad19cedd4a77	Toni Isaias Mussa	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
9ce96742-67ff-453e-ac00-7ff33e141756	Amina Avelino Luis Mala	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
9678767c-7adb-41a8-985e-98911905788b	Josefa Fortunato Matangala	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	19
328675f1-044e-479e-8937-d32fc20ce7b1	Assa Lourenço Novele	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	21
3ff8482c-f32d-462e-ae79-65e359e6f927	Zedequias José de Vasconcelos Motatamo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	21
f6fc8d27-4ec0-40f6-b3e0-3d71d7419da0	Mafalda Paulo Cossa	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
28453faf-19cd-4a51-a28b-b1446f1fd823	Vasta Maurício Mutemba	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
6ffc8de6-d130-400a-b022-c2096250864b	Inércia Elias Chitsondzo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	24
add0f7b0-82dc-4c30-bc53-8f507cbba4ae	Miséria Palmira Ngome Majenge	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	24
b847ee8d-072c-4c05-a9d1-a858e1ee7261	Benjamim Carlos	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	5
e5b6c07d-ded6-4d1e-94dc-2e48dcc02bdc	Ludovina Salvador Ferreira	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	5
39f1f3ae-7880-4aa4-84e5-4153bc418ae5	Salmina Ezequiel Dava	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	5
9d4e8777-f421-4381-9872-8efcf28c3b14	Sualé Omar Abudo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	22
aacde22e-db2b-43df-b144-f51324ef8d0a	Neuza Felicidade Leonardo Nhantumbo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
986322a6-656b-4d59-8961-068202b68304	José Manuel Marrime Júnior	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	23
e3ef8371-5166-40cb-99b1-055eeeac35b7	Alberto António Balói	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
ad2c658d-732a-46ac-b03f-69a1a52bac9c	Fáusia Simplício José	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
382d0284-f060-4b32-8c7c-6715fab51e02	Bienvenue Patrícia Dourado Tchississa	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
96a42ec4-fdcd-40ac-b695-f224d51de384	Jair Antonio Jose Dourado	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	7
48ecb3a9-b39b-4136-89a9-9cf858f2b604	Bento Aldivar Alvaro	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
232a90c6-64f9-49c3-830b-d7e4a06d9a2c	Orlanda Wilson Mavie	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
321a4f83-40a1-45c5-9318-60b7107e4291	Júlia José Francisco	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	6
4346bbff-3654-4445-8474-d58d167ee5cb	Félix Mapedjo	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	9
61a808ad-5c85-4922-a271-03395f4eaffc	Anselma Joice Arlindo Machava	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
d1530c14-3663-4920-93c8-2dacf47c7e63	Carlota Flávio Mugabe	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
224813bc-e3fd-496c-be34-ad5e9c6bd717	Eugenio da Silva Andre Mapsanganhe	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	4
50a3cc14-ffda-48c9-9f5c-2d4230d2cb3b	Nosta Sergio Ngovene	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	4
a1d0781a-05b2-4914-a8bf-2f81ab6029f6	Maria dos Anjos Armando Dgedge	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	36
e9389d2c-b342-4f20-b364-da07f1632a29	Amélia Daniel Nuvunga	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	14
94df3a31-c35f-47e4-8c6f-a771e3dbddbb	Atija Abdul Carimo Dossa	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	14
6704c903-2fd9-444e-b8ee-3cfb72d23ed7	Albertina Matias Chavana	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
0800d485-8729-4d45-bebc-6805a550d868	Crisalia Ester Alexandre Chicane	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
c2e1ba26-2cd5-4b57-9450-4447b23d4478	Natalino Francisco Fernando	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
6f7016bf-2fdf-4279-829b-83b7c4eb8800	Arsenio Antonio Francisco Taula	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	20
de014e12-35ce-4150-9405-bb1be28817cc	Olívia Micas Zimila	fc4eaa96-4aed-4048-b459-dbe5fff45964	Digitador de Farmacia	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	9
92886ed9-f4b2-4c6e-85fd-8618e1db46c1	Lúcia Carlitos Nhamango	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
8d70a673-3dd6-4eb0-a14e-23fb042707d5	Sandra Chalalane Massuanganhe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
15413aed-b312-4450-aac9-7c07f1c20471	Varchia António	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
83f70305-73ad-4c49-b987-d46290bf2179	Ângela Benedito Nhantumbo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
e41a6444-dc2a-460d-96f3-4a464d1c8499	Paula Domingos Remejo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
bd978780-d8c6-43d9-8b80-e86d4c19426e	Fátima Begos	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
d624ebee-8665-489e-84c3-5570c3a58761	Nélia Moises	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
c7f00b3b-6ee2-4933-a498-2661b9d0524d	Anita Afonso Mboane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
f9d348f0-1680-4b7c-9011-00205a9e38df	Alcínia Fumo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
b805d656-e3bf-4264-b596-e20122f52d11	Rany Safilina Das Miras Torres Mirage	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
9c711bcd-7b88-49d2-9e64-f1277ad05518	Márcia Ernesto Magaia	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
f8ccdc9d-a1ac-4ac6-83ff-7f453df44515	Nilza José Coroa	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
8683d6da-8d29-4cf2-8c1f-4bb012df0fd5	Vivaldo Valente Mate	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
bef34925-b10c-46e2-8ccb-e267e4b48433	Ana Nelson Nhadomo Matsinhe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
2f1af680-2227-4e7a-a4cd-4caeeff3c663	Sílvia Bernardo  Matola	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
d1015351-696f-4f08-a933-8e307c4ed084	Eda João Jamisse	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
47444b46-b259-4188-b840-e22d0b57b228	Sérgia Muianga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
31037620-df44-4570-9b8e-bd6d13cf8cab	Henocha Simião Wanela	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
e005e775-02f3-4f01-a7e9-4acd2cccc745	Laura Wanela	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
274526a4-c0c7-42e7-bde9-ab85381cad2e	Alice Pompeu Matola	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
6887081b-4aba-438c-879e-84816da4ec06	Laura Chongo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
6cf3a2a9-1213-41f4-8dc1-8644bc484d32	Shaquíl  Momad Chaual Abdul	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
93d67c79-8398-41bc-8386-03dac875232a	Tânia Marisa Simião Macucule	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
c1655895-99f9-47cf-a281-73456e70abe3	Linda Babetine	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
0e73bcf3-0620-4416-a71b-e4b4a9434049	Vanessa Sigaúque	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
a401ef8e-e0a5-43ed-bba5-d6cd4fe577ef	Subuhia Mugabe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
9d56179a-d735-4188-8ab3-d7707cce5a6f	Neide Núria Joaquim Macala	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
6bcbac11-c000-4036-9cfc-30102a9ebfd2	Benilde Muianga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
02fa18bd-6b77-4030-bbe8-43ad3d0416b9	Adelia Afonso Naftal	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
01cbfbbe-5af8-4e6b-b095-fd1ba3411849	Carmina Bernardo Calima	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
8aa868c1-01aa-4636-beb7-ed09ca58a632	Verónica Divala	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
539aa54d-db76-4c77-9363-3e0d4b3c0a05	Fatima Munguambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
e32713b6-b2e6-4894-ba31-5b4f73eda8bc	Raquelina Afonso Cossa	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
ae838118-8947-4086-93a6-0269b10b4fea	Flávia Cristovão Chicoxe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
d997c77f-eeb6-4e1e-b72f-64820f032fe8	Safia Nilza Domingos	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
c67c73d2-3982-4cb8-8921-79fe4920199a	Biatriz Francisco Laisse Dias	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
ca9c8a50-4657-49d5-8f82-fbf321bdaaea	Rosalina Francisco Lopes Namburete	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
c271cdfb-8522-4b06-a491-29f650c0afa6	Marta Justino Macanda	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
00c6228a-ca24-425b-b2cb-09e09c4a5b55	Itamar Manhique	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
3b2c18b6-41ea-4317-b354-dba00d4d1f74	Isabel Alfredo Sitoe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
d3611ec9-b74a-4fa7-b390-b39d6210119c	Laurinda Constantino Munguambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
43fef7b6-7b99-4e6a-8ab5-c98e21405191	Candido Ferrão	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
15e88dc5-b9ce-46a3-b981-5f266c9af4c9	Tania Mateus Lingane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
0ed009e3-5dfe-478d-a3ab-fdbf07f156ff	Viena Changuane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
7a9c4ff1-1ce2-415f-bb76-18086d85ddec	Célia Gimo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
ee74d528-e7e8-4607-8f2a-9fc42f5ccf04	Dario Antonio Mundlhovo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
475f38a2-d67e-4d0d-98c8-c09cae22ce95	Antonio Nunes Felix	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
a4b49b28-028c-4b52-8f76-6e9e54d396e3	Virginia Edoce  Mondlane Mboane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
7ba607d4-9aa1-4b63-ac6b-32d4179f62a0	Pedro Micas Tchabana	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	30
ed538a62-cb9d-4126-8971-2273c11c9758	Imelda Fumo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
091744be-c003-4b2d-bf36-86de8944664f	Iglésias Angelica Gimo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
400c8d61-9988-4741-84df-adc5c1b209b9	Alima Morima Momade	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	8
a38ee050-b65b-4ba7-9841-8fc0cf6d487c	Rosa Manuel Mavenga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
4b5b155b-3498-4330-a1c9-251ffdc33180	Albertina Constância Tembe	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
1ef7bbc3-4d2e-428b-95d8-b343ce7b5aeb	Rachel Fumo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
c02b4e21-af02-4ae4-b330-e7e16665cf03	Afrodite Gil Nhantumbo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	29
be2b45cd-5ca3-47dc-80e7-7151a13b826e	Zélia Raúl Chuinhane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
bddd4513-3409-49fa-9f51-9a997f671c8b	Elsa Helena Chissumba	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
8bc3b6b0-8412-41e7-b39f-58085a6632f6	Rafael Carlos Ngove	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	28
ab175e16-e467-42b5-a077-de412bcd1226	Emilio Macowa	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
9813fbae-7a89-4b1c-a20e-0b8d9d00c99d	Rute Angelo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
701a8692-9417-4678-bc8e-b0a43e8eb00f	Laura Lopes	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	12
bf031485-5d3e-490e-9304-e3fbaf82bf93	Efigénia Castigo Matola	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
3acb8f3a-8598-4307-b5b1-402d9b7c9490	Elsa Roberto Monjane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	10
aec9359a-8f00-4116-be40-3f9f2aede7a9	Vascana Caró	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
75f9ceae-11f4-4491-8a63-011a9c01e256	Albino Cuna	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
79a8b3b0-41ab-4c20-a681-b18a285c796e	Nelma Gimo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
33008679-4721-43b5-9421-83c932840223	Yolanda Elias Mazive	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
670be34c-b1f2-402f-ad22-015c22e4ac55	Marta Dimbane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
84c5bf6d-0eab-48ae-9758-d63145c5b532	Ana Vania Francisco	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	16
e36f395f-aeb0-4295-b2c2-89931e2f4460	Gertrudes Matavel	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
bf447f56-9326-411b-9b41-6bb26abce607	Albino Mahoche	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
36b37f22-9ce4-4814-8e50-0ce55943b753	Rosita Luquissone Khani	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
6529d299-5f73-434a-9d73-27e5625177db	Dinis José Muchongo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheiro Comunitário	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	17
9af19317-d010-4d9b-a8fa-fd61a3919215	Noémia Chambal Muianga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
b0edcd2d-d202-474d-adbd-f48ef76774d1	Inalda Fernando Covela	ebb399be-befe-4e8a-b2d5-3eef5db65888	Conselheira Comunitária	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:18:44.731655+00	2025-11-18 10:18:44.731655+00	11
4f168b8f-0d2a-4fed-acfa-61e8f776e77d	Inusso Issufo Jalá	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
cd811f8a-33ac-4560-9850-1228e41af37f	Joana Fortunato Cumbe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
135cd89b-7ed7-4649-92ec-916ae01dc254	Chizel Jaime Canda	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
599c82fa-82b6-4aa0-b548-01f22183fbd1	Franicio Francisco Jose	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
cdccce17-dec6-4abd-bf46-ecf6816621bb	N'Sona Castigo Duarte	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
d226425b-a792-4a02-863d-609467fb5e10	Egina Paiva Dimande	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
dee3035c-a17a-45cc-8d7d-0fe35658f0c0	Salomao Artur Nhantumbo	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
af646543-5404-475c-a4fe-c2bad5fa97cf	Juvenal Constancio Nandja	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
6fbb4cab-9745-468a-87ab-e2b148e52225	Lidia Julião Tamele	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
785f8457-fbd1-4f31-b8ec-a8e5d2bb4a1d	Rosilda JF Vilanculos	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
2fabf496-3b5c-4773-b4a3-5f0bd0640115	Amelia Macuacua	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
92b1cf8a-7b92-42d2-b990-20138a280afa	Gracio Mahumana	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
3d0a97e0-07cd-4d4b-933e-1c636d08e6d9	João Mafunhulo Paulo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
b87ce5a3-7b27-487d-b5ae-55313b6269e4	Alfredo Pedro Cossa	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
cf06d0d8-47e7-432e-afef-2c681369d3a9	Americo Fernando Massingue	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
f3895a6d-e7e5-4c8b-a1dc-b0e00778611d	Julio Caetano Filicha	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
6c28d7e7-b9fa-464d-be16-a6bb8bf84878	Lilyana Massunda	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
f9eb431c-5520-4ec7-b8be-d79276c0d7f5	Célio Elias Ernesto	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
de6e5b19-74e2-4513-98ab-ddfbffaad5d6	Dionisio Alberto Muhai	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
914d1edf-2d6a-4125-b4d6-f2102eba9ef6	José Alberto Cossa	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
a05a5d3d-e838-423b-a3d4-7dea9f5dd7d7	Fernando Isabel Suade	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
d5ac871d-ee4e-4c70-8ad2-b9cadc5dfd15	Fernando Moises Mucavel	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
4b99e696-82e4-4513-bb44-6d33eed3d00e	Linda  Aina Fernando Naia	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
f3a7c64d-d11c-44b4-86f7-a2d880f9280d	Ricardo Joaquim Vilanculos	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
3a902092-03bb-4d1f-816c-f65223391f0f	Fernanda Manuel Mulhanga	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
cf274967-9607-4adc-8ac8-27572fdd0ca9	Domingos Alfredo Mussuei	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
edd306c2-7ece-4e3d-af5b-41f3778866f9	Milton do Rosario Angelo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
558ba8ca-3805-4cba-a0fa-8d149f2702c9	Freitas Alvaro Mazure	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
76107366-563d-4bbe-a4c2-bf69c51ef466	Filomena da Conçeicao	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
3168a676-d75d-41a6-86a0-c2f780c42a66	Leonor Aida Sendela	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
458caf22-0c49-480b-9b38-ada84f738434	Zacarias Cardoso	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
6327081e-5f0e-4288-9e86-19f6b5ba558b	Jessica Julio	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
bf951189-6c1b-46dd-b60d-ebfe72c5caca	Abibo Paco	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
93738459-37e6-4b12-85b0-6acfbfb6e466	Saulo David Tembe	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
a28b9605-9226-4588-8664-385eed766035	Jeronemo Antonio Mandevo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
25ce3411-0b68-4378-907c-ca1d5a3103dd	Mateus Salvador Vilanculo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
ef364dda-f530-42e1-a870-159b5e5141dc	Lourenço  Romau Mahanjane	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
895d5319-858c-4aff-9897-f6e217381701	Isério Felizmente Antonio	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
59b529ee-4c32-4dc1-ae13-c3367f86cbf4	Santos Jorge Matavela	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
0dbfb445-ebed-47ba-8e58-64f8d2556e0e	Neves Pedro Daniel	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
8b25bc29-f242-4d1d-a635-3972a41bf965	Santos Jorge Matavela	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
61a5a182-b56e-4f88-a479-7655b325a854	Arcanjo Junior Ricardo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
18e9557c-e51d-48d8-9d16-dbfd7161f600	Joao Mario Macamo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
2eafb97e-2a74-4d08-b1b9-850e5fc6d538	Abdul Gil Langa	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
bf67a900-b97d-4a6d-b116-facf07fb5eed	Laila Luisa Pinto	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
1f847f96-bfa6-4dce-b061-db432d789b17	Maria Francisco Meleco	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
3fff4de5-51a6-46c3-a5bc-28376502aed9	Antonia Vladmir Dinis	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
0fa3727a-2c19-4ba0-a524-1f11116302e2	Isaque Leonel Icuro	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
a8f96cf8-9edf-4867-95cb-5db1bf6bb14c	Fabião Lourenço Nhamuchue	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
7aab3659-bc12-4b64-85f6-1d75074556ab	Anisio Jorge Taela	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
ba5f158e-3748-41d6-87c1-2b6e85bd4f8d	Elsa Nalzia Nhambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
cb56fc55-25b8-4125-99e9-5d62f210e80a	Tony de Neto Mabota	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
4e989fa4-59e3-4d3d-aa25-40cdb5fecfd7	Pedro Ernesto Manhique	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
c14f047a-1e8b-41b6-933b-e08f565827a2	Domingos Comissario Junior	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
4696c52a-844f-4623-bc6d-eace4ce4da0a	Ernesto Eugenio Guambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
eaf9d871-496f-4602-adb0-e4452edebef5	Manuel Isaias	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
cd904b83-414a-4357-8ea8-625285039573	Carmindo Ananias Mate	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
b8800d29-a660-4c21-90de-e0e5667eae0d	Ernesto Simiao Conjo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
556642e5-57d5-44d0-b8fe-c2ca5b437173	Isaias Leonardo Rumbane	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
e044e1b0-8813-43b1-9a22-9079bbde063b	Armando Paulino	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
5f2d3715-b587-4427-bd75-cbc187bbfdde	Fernando Paulino Matola	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
009f15b8-a778-40ff-a08d-8b999a835433	Gerencio Oracio Raimundo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
34aa8f01-28c4-4095-adff-3ba6d94b33b9	Tony de Neto  Mabota	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
d2bca8c9-f815-416c-a020-5a795ef9cb63	Leonor Cristina Tila	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
b6be5bc7-c557-40bc-93db-ad004479159e	Marina Guambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
f00e48a9-3d1a-4fa0-b883-281582d49afc	Elisabeth Nlhancongo	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
04611fe9-ce0f-4319-9313-b403849c36d3	Carolina Mandjate	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
1f8909df-b764-4c89-885b-d9fcb30d73b0	Aurelio Langa	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
f237c00e-32de-454d-af22-b8d7ce875d0c	Clemente Alexandre Chume	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
22ff5760-8c15-44dd-aeab-babeddf3091a	Fernando Napala	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
3bee0a7f-d441-40a5-8663-5c9835df99e1	Tomás Alexandre	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
0b4bd29f-0b6c-48e8-b846-e945f1ce001b	Pedro Daniel Cuna	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
03f353ae-ec95-4a2f-82c7-1410ad46cee1	Samuel Governo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
1a6b9f8c-40c7-493b-8dc0-cf9a24727db2	Yara  Armando Mazuze	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
ad1939d6-68d4-495b-97f1-02f1d3a36f7c	Sara Sambo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	18
e4a18901-10c9-4a97-9e48-46b5e18329d6	Elísa Eusébio Mussagy	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
479d1580-be33-424d-aa34-19bf5147cf26	Gabriel Cumbe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
9007e925-7135-4645-9e4b-1fb14db05bdd	Cleber Mario	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
1c42ddd3-5fb7-41fb-9572-9306fed5642d	Jorge Francisco Chirindza	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
b2398616-f59b-4af7-9b9c-afabc7df7307	Alegria Adriano Maligo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
0ae20edd-27bf-4b1b-a117-7a3bd88a167a	Edson Sorte Gabriel Banze	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
982b8b7d-7ac6-4d5e-814b-9fa9e533b04b	Acelio Carlos	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
f20e6487-3bc8-4224-ad3d-5b9f74679171	Augusto Graca Mahe	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
f638616d-8150-4ab1-943e-6ff8f99144a7	Domingos Joaquim Jão	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
41a3f92a-b412-46ce-a1f1-89bc48137ee3	Egidio Ernesto  Manhique	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
d36ae2bd-fd33-460a-bc28-2c1eb6e55fa3	Hamina Abakar Faquir	ebb399be-befe-4e8a-b2d5-3eef5db65888	Coordenador Educador Par	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
26a42771-52e4-4e39-87d2-76eb01a80cfd	Margarida Augusto Tinga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Coordenador Educador Par	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
98539cab-4e87-4da6-82f6-6a8cc6ef22f8	Catarina Augusto	ebb399be-befe-4e8a-b2d5-3eef5db65888	Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
022e6d83-2566-482f-9171-26e7d45491d6	Fina Bedasse	ebb399be-befe-4e8a-b2d5-3eef5db65888	Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
01abe80f-edc8-491a-9019-c8666d84251f	Josina Arnaldo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
d120117c-ece8-4b79-8c6e-b0f98c46042c	Mariamo Hagi Selege	ebb399be-befe-4e8a-b2d5-3eef5db65888	Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
6818982d-90a4-4dd0-804a-0666728d99a5	Nélio António Cuenleva	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
d2393906-3c4a-4926-a20e-a072f59dbaf1	Isabel Armando Chambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
01e09877-f971-494c-b3ed-c4faaa8307d1	Lucilia Daniel Macome	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
8c6e397f-ff06-48f3-ab95-c64d27db4b1a	Celeste Américo Melembe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
24b771fe-9a4d-45d5-8424-ea038433275e	GuiIherme Andre  Macamo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
f240c399-477f-4ca3-90a4-d64671b374f8	Afonso Moises Muhamade	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
980decfa-16ae-4677-b9fd-c08a3d4451ab	Rosa Cornelio Chimene	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
8b1f6d96-ee12-4e41-a1cd-8949982e2753	Jose Alfineite Junior	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
21f4dae0-5c5c-4959-8277-62c8d3ce1f55	Amelia Raimundo Cossa	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
40282a4a-58f7-4039-bc35-1a64fba082c4	Constancia Carlos Tovela	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
8603878c-4a3b-4a59-9410-19eb231a52da	Nacoma Santos Manuel	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
a77e930d-199a-4bb6-957c-5fa710fe0656	Letícia Hermenegildo Mboane	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
a300961b-3283-4960-a204-3ccdc9e5dddf	Afonso da Costa Cumbana	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
1cf65b0f-ecee-48fe-a461-82f4c9c81f68	Vicente Domingos	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
c2c2aa07-fa2f-496c-b640-a80b9849721f	Gelito Hortencio Joaquim	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
fee76bdf-f719-4b03-adb3-f8ca31e64ddb	Martins Condieiro	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
d28edd1d-6973-4b4e-9dd3-d91264130c90	Carlos Sergio Muchanga	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
58076b55-e739-4926-a4c2-1f1746a13369	Juvito Jullio  Mangue	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
6500f2fc-5e0e-46c3-885b-26679e1594c3	Carla Liria Mondlane	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
c9aace59-0946-46e1-a8d5-af24f7c06e2f	Alladino Francisco Gomes	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
b6643f09-546f-43e0-b075-dcd6a465c1e2	Sousa Roda	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
e02697a8-4ff5-420f-8986-543cd9310aeb	Helio Joao Afonso	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
5bffc7e5-64cf-4080-ba4f-dbb61f5e3a08	Orlando Marcelino Ernesto	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
2f433b53-9d7b-4752-918e-1602cc5ddd3b	Antonio Jaime Dimande	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
692e8855-d18a-46d1-870e-1e85e3b71d30	Amir Abdul Bayate n tem numeo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
4e0f7e1e-415e-4a9b-85c8-5ce5bd8c4548	Ivo Luis Abdala	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
a5790ed4-af72-42d5-82f9-d5b21721ac5d	Stefania Francisco Matola	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
c4378740-21fa-401e-bcd6-be98c80a978d	Khenny Felix Manhique	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
10d262df-d26f-4f93-b961-cdb8c67c1311	Wilma Julio Nuvunga	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
093b62fd-dcd1-472c-be4c-60b0a9ebe663	Rosa Ruth	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
c698c084-dae5-45b8-89bc-5d00289c7c32	André Macuacua	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
4caffb0a-0787-47d3-9fc8-edfdd179459a	Valério Francisco Jovo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
af3730b1-98ee-420a-a158-c5320e5ce74a	Nelson Canavia	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
7306d5be-714a-4a0a-87d5-de257c0dfb3f	Fulgêncio Almeida Zavale	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
9833e3f4-19da-4754-83cc-598b4d819254	Tonito amadeu	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
305a55d9-acc5-482b-a90b-6bc70fa70a14	Nildo Banze	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
9f6e5b5f-d65b-4c93-b8df-97286e86bd43	Jose Niqueneque Zonge	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
4da8888a-8c4d-4685-8dd4-c4bd2b8e8313	Lino da Silva	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
b6bdd951-9712-4151-be7e-9bd7d245fbcd	Heurides Félix Guambe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
20ccf0ed-ead1-4cbc-a8b0-dae0c177fa2e	Nelzy Diana	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
6247aab4-8fa9-46b8-ac36-24ae98821a44	Josina Castigo Matusse	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
2908cb12-2aca-4b85-972c-b3acaf883733	Saugineta Ernesto Mungoi	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
eb473ea0-6f28-4094-a21f-9bb1ce9963e4	Bélio  Alberto Mucavel	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
f136826b-b5cb-4248-b75e-4759a6d3d7aa	Jossias Raimundo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
44478c91-4b32-4cb5-bce3-4e425f78ac99	Stelio Manuel Guiamba	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
6d8b6c2f-e2c7-45d9-9e62-71ba0e7cb8f7	Renalda Simiao Ngulele	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
2c7b8be2-0f19-46f8-97fc-924213b985d9	Edith da Edna Moises Nelsin Cumbe	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM -US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
3aeb9858-9e75-46c3-b50d-009d7ccb2bdb	Laila do Ceu Matuque	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
7ccd3358-292a-4b23-9edf-7e7ad06763b3	Lucia Dulce Ngoca	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
ed105331-fa10-4b90-b393-c520c2e10c80	Rosa Domingos Tsandzane	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
5fd41338-df55-47c6-8808-f14687022933	Julio Americo Mambule	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
dad9f813-678e-4026-b118-92bdb8e4769b	Criscencia Salvador	ebb399be-befe-4e8a-b2d5-3eef5db65888	AJM-Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
325bd4bd-4773-4395-a2fe-2e23472a1b19	Delvio Paulo Dimane	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Coordenador	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
4976e2c1-6684-4541-80d9-d7e3323e3524	Wilson Fernando Cumbane	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC-US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
cc0b442d-f938-4ae1-ba07-44ad44b60fb9	Alberto Elias Chambo	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
fb48b590-0225-42fc-9327-93c18dfafe6d	Sergio Osias Cumbane	ebb399be-befe-4e8a-b2d5-3eef5db65888	HC- Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
b6551721-7910-4c12-8ed3-99ddb7ba3d35	Adelia Carlos Mimbire	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
a5620300-00ad-4cce-b91e-f1939a594988	Engelina Xavier Gavice	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
c0104cfb-13ed-4ee2-b805-32c2698686dc	Herminia Anselmo Quilambo	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
cbe836c1-16ec-43cd-a39f-928f2bc5910a	Ligia Basilia Zefanias Chissaque	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
f0ae2687-6b36-4f56-af62-9bca5ec65891	Marcia  Virginia Macuacua	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
53251268-bdae-472b-a0d8-10c80842167d	Nura Saide	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
4728df8c-eb11-4a61-b643-a6f7d2e28aaf	Otilia Julio Bila	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
88853db8-3564-4fd4-a131-4e03b1ebe4fe	Rosita Pedro Ngulele	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
ab0e8914-55a2-4978-95c3-6228ad086750	Vania Jose Uaria	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
23937208-e428-452a-8837-0a9261427822	Almera Venancio	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
1b1f3d04-79b8-4e68-a382-cd42c54c2c00	Celeste Mauricio	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
d1a6c6b0-a57c-4103-a1bb-763bd8834372	Elisa Amade	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
44abb630-27ed-4d32-9d11-a3f18d7c214d	Gilda Joaquim	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
3fddc44e-1b75-4140-95ea-23b38898e45b	Gloria Jose Baloi	f460430f-d842-40a4-8712-293ecb80546d	MM Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
b2eb178a-4207-4c11-8cd0-8d587c20aa5e	Hortencia  Carlos	f460430f-d842-40a4-8712-293ecb80546d	MM  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
5bb5bbeb-0be9-4946-8187-570cec72f0d7	Marta Azarias  Come	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
c280cc3b-5a71-45a7-b012-ea57ccd06d6c	Nelia Virgulino	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
7e4deec1-edf7-4339-bf70-25074373e27d	Rosa Armando	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
c01161d3-24c3-4706-94a7-9fb4f1ea3e1c	Victoria Antonio	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
33413ad4-a2e9-4599-95a5-42fbc627160e	Adelaide Lino	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
6e5c16cf-5471-4fe9-92fa-bee3c1754e28	Carla Constancio	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
b4b8c8f4-2b55-4f60-aac3-7fab0db402b7	Celeste Joao	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
5b309f37-548a-4a6e-9167-7f143724fa73	Celeste Jose Nduvane	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
239f8cc2-19e1-4145-afd8-33a55252411a	Elisa Manuel Magaia	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
99c9796e-d626-4977-9c29-9d1aee9c2383	Felismina Lina	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
eb99b5bd-f42e-44a1-ac94-9e5a6310d6db	Humberta Sergio Cavel	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
aef2328b-183f-4d35-bfb3-819f33c29fd5	Marina Salomao	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
c9847e1a-55d7-4a46-92e0-66b7da47cf69	Miseria Jose Macumbele	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
438f65d7-3004-42ee-8ae3-00110976c704	Victoria Luciano	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
fbd73fd6-1b45-4c4b-a9cd-9d09c1936a89	Zulfa Simao	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
fbba5e3f-7421-428b-abe0-865cca56e332	Adelina Romão Matsinhe	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
69f331a8-7fe5-4680-b935-5d4aa4a730a6	Aida Paulo Matusse	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
6ebbf3a2-d762-4c11-9e39-3657322a8665	Ana Julião Chambisso	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
306ec283-4f4f-46a6-bf28-b6d7abec89b8	Anastácia Francisco	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
010bd087-345a-4f3c-8421-b4b70afd20da	Felizarda Raimundo Dimane Munguambe	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
4cb1327b-7438-4432-9313-0056484cfb66	Amelda Alberto	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
655684af-9c15-43fd-8808-48977270bab9	Amelia Noteja	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
9dbb0ea4-f468-4598-868b-1887d1b1db4a	Leonor Laura	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
fed93fef-6852-4c8f-8b2a-c56d2957aaf4	Lúcia Muianga	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
84517487-0f63-4500-820d-52ada238bdab	Nolasca  Adriano Cuna	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
87d00dfa-3898-4e14-9025-b31772145776	Rute Jorge Uamusse	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
06378684-4c82-4d6f-a934-12a34b1cf472	Sónia Manuel	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
f95102ec-58c8-4af0-8f97-58d846ab6cec	Yelen da Greth Francisco	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
f699dcd5-278a-4914-b57f-db323c9e3434	Nteasse Safira Sambo	f460430f-d842-40a4-8712-293ecb80546d	MM  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
9d476700-0f21-4f9e-bb0d-6db4d621f9a4	Victoria Sitoe	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
4a6d147a-bf3c-47ca-8fce-0b1aa0a8093a	Cristina Inácio Nhaca	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
885fa57c-4e4f-46ab-b96a-de2e7e594756	Cristina Roberto Chimene	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
01b3ada6-3705-4c2a-9b35-76896275f717	Dina Manhique	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
adeb8b4c-5874-4a8c-ba79-9ca529bf51c5	Esmeralda Machel	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
f00e2e7f-05d8-4bd4-99a6-dabfb55e2345	Graça Simão Tomé	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
1fabe187-1761-4c45-9047-bee2845ad9b1	Rabeca Inácio	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
588e54e4-07de-4bea-a5d2-dfe8fdc7e91e	Rute Abílio Simbine	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
4f981152-0b1f-4a5d-8eb9-5fa138eec452	Adelaide Tomas	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
5703dee9-32ad-42da-8323-fb4baf64ce52	Berta Francisco	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
7a38f3c4-2485-413d-9283-f07206c1307e	Celia Luis Niconhela	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
adac2df5-8f28-4a83-8b61-86a315dafd82	Fernanda Lucas	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
eb9a4da3-4b26-494f-b9e9-796e67656431	Florencia Jacinto	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
7aec9b3d-72e8-4fc6-9df7-341deacb8e1d	Henriqueta Tivane	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
f67b298f-ee2a-4683-aca9-1f635476ebab	Laura Joao Covane	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
06d731bb-99b4-4732-9b22-02388600f016	Sonia Marta	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
bfb8e7a9-3d9d-480f-9c53-5d6513ecd0dd	Veronica Taliao	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
e5a2fd66-72b6-4698-b2a2-d161f3ceb441	Eugenia Duvane	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	5
04876b4d-8dfd-47a4-b8b6-5fa564fa3b1a	Maria Albazine	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	5
3b5d3ef7-2e74-4e4b-a150-59e84771dbc4	Talmigia Raimundo	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	5
7c35ba27-03cb-40c7-bb7f-81bb97d96bcc	Victoria Maria	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	5
108c20a6-62dc-4795-8ab0-07b27f76168d	Alexandrina Fernando	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	26
0c2c1bfb-c986-4ad9-bf61-476188f59e46	Biatriz Jossefa	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	26
ed3530b4-3b79-4ea8-b97d-fbeda9b1c658	Marta Fernado	f460430f-d842-40a4-8712-293ecb80546d	MM Super comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	26
a5c775b5-ee91-4aa9-bb5c-b7fc7e4995df	Ana Paula Rabeca Macuacua	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
b55423b1-0104-4cff-8a1f-9a1fe9bce576	Inocencia Alfredo Cuco	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
215178c0-4396-41f5-8e18-2383511d38b4	Luisa Inacio	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
093117ba-dbf7-4466-b3ed-17978386036f	Mariana Armando	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
73bfd015-bac3-40c1-8bda-0e2ed490d80b	Sara Jose  Amadeu	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
40821068-1939-46b3-bb7a-468770367397	Elisa Eduardo Matola	f460430f-d842-40a4-8712-293ecb80546d	MM Super da Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
14e46b40-63fd-4cb4-a67e-37769d8a1f99	Inocencia Filipe Mahota	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
c08de13c-7b5f-4a9d-9d40-17dc8ca58d54	Laura Antonio	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
55828507-b3eb-423f-ab90-e4a6779abe91	Lucia Bernardo	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
426f055a-099e-4009-b602-855db0fd848d	Lucia Nuvunga	f460430f-d842-40a4-8712-293ecb80546d	MM Super  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
6c99aa3b-bfa8-4f90-8466-3b617d6cbef9	Chelsia Carlota Monjane Zimba	f460430f-d842-40a4-8712-293ecb80546d	MM US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
3fcd1dcf-77a0-4912-b1fd-8c3fa36c822f	Delma  Nisia Arlindo Oliveira	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
d899bcf9-5f84-4721-9afe-9b63f7174eb3	Fatima Sonia	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
21bdc941-6070-4604-9a44-e8c20a755a11	Felismina Tembe	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
14d7d75a-c1a6-4e68-804e-4b112db3d04e	Helena Ernesto Tembe	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
7bb192d7-4a40-48de-bed8-9a872d1b2664	Joana Alberto	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
08208f07-7863-4fce-9079-00592e124240	Lidia   Sergio	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
3f87219e-5f79-4eea-ac4c-14cd05b69c4f	Olga Fernando Madule	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
38e0f6fc-ea1f-493e-9475-92d67a5781a7	Salva Ernesto Lorenço Massinga	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
32d02058-d703-48c2-a9a0-a8255c40f648	Reginalda Fernando Mussane	f460430f-d842-40a4-8712-293ecb80546d	MM  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	5
fd0874c1-034f-4be6-a09e-065d7158d9b8	Aurora Francisco	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	18
e5e31ca0-db44-4a2a-b6c3-e4e7483b615b	Inácia Nhaca	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	18
e6d46d61-88ae-4735-b9c3-a8c668159e01	Aldina Albertina	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
1b7ba82e-cca8-4dbf-aa12-46793c8b177a	Carmen Francisco Augusto	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
d4ca8b00-6473-4d9a-bc66-cd3cf112903b	Esperanca  Antonio	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
e6dd9469-442c-4919-b4d7-0b556031c792	Juniveva Carlos Mucumbi	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
647557c2-7901-42f9-b2a3-03fbc78dbc1a	Isabel Cristina Salvador Machoe	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
691a8576-247c-40e5-a3dd-304aa40d9d6f	Isadora Jorge Bila	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
12bc6920-592b-4844-bac0-5eef76338bca	Joana Alberto Chiboleca	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
4ebea26d-3b6c-47ef-8ad7-73bacb2a551d	Leonilde  Feleciano	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
09071e79-36b6-4798-99a8-f04b45b92062	Olinda Pedro	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
7433f77d-db0e-4b55-8718-725a283b614e	Tucha Belarmina	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
d3017123-98c5-4258-a89e-2133cac25162	Dalia Albertina Mapanzene	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
6006ac58-5241-469e-8f7a-d70c73c0a729	Ilda Sulemane	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
fcc5b7b8-04f5-46ed-bbb0-4fee4755fa73	Rina Augusto	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
c4d97498-a0bb-49c2-adfc-16a6beb0cab7	Rosa Arlindo	f460430f-d842-40a4-8712-293ecb80546d	MM Super comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
fbf26ac3-94ce-4718-85fa-f16732281ac6	Sandra Armando	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
b013bf77-2a04-40dc-abda-088d743d5897	Valéria Leonardo	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
f16df62b-4a3b-49fe-ab8f-ad2a9e5b3435	Virginia Estevao Mulhanga	f460430f-d842-40a4-8712-293ecb80546d	MM  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
83d7488e-759b-4d57-83d1-1b3430f26c10	Argentina Ananias Mazuze	f460430f-d842-40a4-8712-293ecb80546d	MM Super da Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
64a51c65-d439-45f6-860c-98c630a8a9c8	Carla Ndimande	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
06c0ec27-ec66-4bb1-8120-c8d1f9a3161f	Ester Zeca	f460430f-d842-40a4-8712-293ecb80546d	MM  CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
a10916fc-cf59-42d6-adb4-e80d0473386c	Isabel  Eugenio	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
24822393-17f3-44fc-bd43-8591de747dc7	Janete Luis	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
a22ab32f-cdf9-418d-b01e-1dfcfddd1fca	Judite Alexande	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
5d97cb52-38ed-4e61-ae12-aa6eace6bd96	Lucia Cossa	f460430f-d842-40a4-8712-293ecb80546d	MM Super da US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
686c5e2e-afa4-43ef-b8b2-62c2e574bb54	Otilia Fumo	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
40db15b3-94a0-47b1-b0db-7b9f41a57a57	Carla Fernado	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
73f023db-1369-4401-9713-d681a1b7399d	Francisca Isaque	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
72a2abb5-a83d-4ad9-9301-5d2fa3dd59ad	Francisca Jaime	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
86298a6a-fbd9-4179-bf04-1332662e07e1	Francisca Joana Massango	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
8b6fd147-152a-4852-9331-198ba4c5b670	Isabel langa	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
0452cc54-ab0b-42cc-b5c0-07087ee42df6	Maria Salvador	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
d4202ca5-5d35-4b57-963d-8c03cb20e349	Amélia Alberto Nguenha	f460430f-d842-40a4-8712-293ecb80546d	MM Super da comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
fdb7d932-8960-4537-9f11-a77e2aff0c3b	Anelisa Francisco	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
5b5b4ce3-f65e-4596-b99e-8aab79511546	Ester Aurélio Maússe	f460430f-d842-40a4-8712-293ecb80546d	MM CCS	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
c969cbec-9cc5-4a94-b868-83d3763f322a	Fidélia Aida Massango	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
46bb2e52-bd83-4623-a747-14e7cd6a8fbc	Saquina Quiodosio Samo	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
e1af02f9-53b0-40a3-82de-f658e21a3c4b	Vânia José Zimba	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
f8279b57-9d9e-447d-928a-29187a4636fe	Victória Noa Nhamussua	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
60c2cec0-a01d-41cd-9aa6-f71ffe268636	Isabel Mahuia	f460430f-d842-40a4-8712-293ecb80546d	MM Super  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	9
ddf694f0-6775-4f6b-87bb-fd31578c6ba8	Jossefina Monteiro	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	9
b5ba9e3a-b802-4b70-ba4b-6dc719cdba7d	Laurinda Armando	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	9
a8e47215-f14c-4408-88af-7c2135026778	Lucia Manuel	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	9
c1510c00-33c6-4fe6-86e2-9723d3bdc4e4	Victória Alson	f460430f-d842-40a4-8712-293ecb80546d	MM Supuer Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	9
e46472d9-f1a7-4e3c-a5ff-9aed53eb8474	Dolvina Secretario	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
63819b77-b3bc-42ca-84b9-40a81e42800b	Helena Fernando Sibinde	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
1e9d9ea2-8357-4fed-88d9-021da6a5703c	Zélia Manuel	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
40055517-d1fc-43b5-8f72-d5c8ef0e1aa5	Elisa Osten Waleque	f460430f-d842-40a4-8712-293ecb80546d	MM  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
847441ac-fb62-4e27-871d-435f8c3ae16f	Ivete Dimande	f460430f-d842-40a4-8712-293ecb80546d	MM  US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
c7e92061-e78c-4cff-a06f-b75b19734de2	Alaina Feliciano Guambe	f460430f-d842-40a4-8712-293ecb80546d	MM Superv US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	22
83743d07-41aa-4921-aa9c-9edfc63d18ff	Ana Patricia Pacule	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	22
b88f9cbb-5168-4e9f-9677-8b1e5ee14881	Nilza Maria Magaia	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	22
417f2f5d-813f-45d3-88fb-a362b58922fc	Rosa Lourenco Bila	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	22
631482ac-d394-4378-a6f8-4416c4d918ae	Ana Antonio Muhai	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
d7746538-4f0f-4622-b27f-5e22bf912c42	Ana Rosa Tovela	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
f6395906-9710-499c-a1da-c253657fc73a	Anastancia Albino Chauque	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
5aa2690a-e1d2-4951-acb0-83e49c4e5cfc	Maria Armando Vilanculos	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
e8da9324-24bf-49d6-88a2-ddabfdc1f822	Neidy Lucia B. Nhassengo	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
11bd263d-57a2-4943-92c5-588815622dbc	Rosa Ferreira Macua	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
33f2e097-2175-4341-b69a-bf3a78830299	Cacilda Fernando Massaramo	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
9f99d667-999d-4dce-a076-9732deab12c6	Helena Custodio Machava	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
6688a555-bd40-49c6-91da-04967468f5d5	Joaquina Carlos Bila	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
5d715421-0443-4d3d-a738-cad42e47c747	Magda Omar Jose	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
9cafff3e-d0e4-43ce-9d74-2120dbd6e561	Nilza Maria das Neves	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
24a93e3e-f901-47e2-b19d-d1911873c959	Valdimira Julião Chiziane	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
4dbbb45d-0d77-46be-aa32-24042933d123	Joaquina Carlos Bila	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
d6db8f66-022e-444e-851f-5b067263de7c	Valdimira Julião Chiziane	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
4958a4a8-198f-44c5-8515-b3700476bced	Magda Omar Jose	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
7b5a3085-c8bd-4dd2-b401-856c024fd7cc	Nilza Maria das Neves	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
0aaf5b91-4373-4d49-83b9-f6164171c830	Aida Armando Magaia	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
d0b707dd-a5e3-447f-b5a8-d67cc641c1dd	Amelia Albino Gagale	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
1b258fc9-9a2d-41d9-afac-d5f9a3abfac6	Cecilia Ernesto Manhica	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
431e3b86-2e6b-43d9-bd22-407d00260f00	Celeste Fabiao	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
509bcdfd-974b-4f6d-b91c-5318778886f7	Isabel Marrengula	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
f2d08f2f-fa49-4f7e-81cc-f87286360386	Ivete Maunze	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
0fe3d29e-557c-43f4-9d35-5586610f2498	Teresa Sandra	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
00073926-deb8-417b-b0be-1f5368453893	Aida Armando Magaia	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
e70bd650-9176-42d9-8da7-5662127e4bdd	Elisa Hasten Waleque	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
bd3eade0-d92d-499b-a758-8c0834291b6f	Isabel Marrengula	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
a71755cd-8ab1-4f44-99ab-da4ab2cb4e2e	Teresa Sandra	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
676003b9-b78e-4af2-adda-93a6cb927430	Cecilia Ernesto Manhica	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
9c355bb2-5b64-4c59-81d6-0deb3c3be366	Ivete Maunze	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
12ee3efe-0ba2-48fc-bc1f-a8e39366cc66	Celeste Fabiao	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
d100ef71-06fc-4ccc-9e64-0787e5edf9b1	Amelia Albino Gagale	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
2ef439fe-958e-4e7d-a065-e17b4d2554e8	Albertina Cecilia Gagal	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
5cab46a3-25df-4df9-9316-6bf41466dfd2	Cecilia Luisa Vilanculos	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
7e29a051-164d-459f-b2c2-123381d309e1	Emilia Caetano	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
add182ba-1ef9-47c2-bebf-a8ba6b050b8c	Josefa Bengala	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
c3efc74d-9ac1-4c5d-9792-b49d9e026fd2	Sandra Marta	f460430f-d842-40a4-8712-293ecb80546d	MM ARO	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
e66612d5-7cb1-4166-a8b6-ba073207c299	Virginia Helena	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
175a2d4b-084b-488e-b08f-c68eee9be1be	Ancha Sergio Fumo	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
a2665be7-6041-4e0a-bef8-27a1282a64ef	Maria Ernesto Nhaca	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
a975ace5-1f87-4c05-8e58-eabe84b33dc2	Carolina Celina Carlos	f460430f-d842-40a4-8712-293ecb80546d	MM Super US	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	2
bbd82e9c-431d-4c8a-a1da-4618b0c6da40	Amélia Daniel Muianga	f460430f-d842-40a4-8712-293ecb80546d	MM CCR	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
aea46326-b82d-4d9e-868e-05823000ce7a	Nálzia Manuel Nhambi	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
40e362b4-93f3-49e4-90d4-3dae2b5751b7	Sónia Manuel Manguene	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
09707d9c-a7e5-4424-8106-de9c6a6a8974	Veronica Bila	f460430f-d842-40a4-8712-293ecb80546d	MM comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	16
beb525d2-744c-457e-b413-2d88652d8615	Amina Reihana Idrice Nhumaio	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
7a326210-cdb9-4b9f-972f-ab1acaefb2e9	Ilda Rosita	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
552b1a56-6263-4aa7-9369-8681a5ed7a29	Isabel Chicole	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
1599f3d9-36ef-4622-ae1c-78e949092eee	Tanzila Ibrahimo	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	12
e8b82a3c-e196-41cd-89f5-f2f97b47dd38	Felizarda Magugule	f460430f-d842-40a4-8712-293ecb80546d	Educador de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	19
5a282bc0-67ad-4453-8f8a-cd9d72d559d9	Serafina Pedro	f460430f-d842-40a4-8712-293ecb80546d	Educador de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	30
e2fc0372-7195-4fc5-b7ad-a0c312f4d552	Laura Tomás Sengo	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	25
448558a7-8118-4719-a631-cdcc9eef2061	Laura Ermenegildo Chilundzo	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
815f517e-6f40-4298-9e22-b5edc69a2aab	Saudina Louremço Mate	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	3
1425d373-3ee6-479d-832d-28d48e664a32	Alzira Paula	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	5
98b21a39-8878-448b-8626-7d125c2dfd99	Cacilda Evodia	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
d610064c-785e-4ea1-901d-993618990d7d	Cecilia Gertrudes	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	6
8ec054a3-4c9e-4e5d-adea-da365c7e1f28	Mercia Franice	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
a75f12f8-5a06-4d7a-aa7e-004f09728141	Altina Samuel Mabote	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
9d16e49e-6f23-4b8e-8de9-6323ffbf761c	Maria Crsitina Matusse	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
6521ea67-fbea-42fd-ba43-a8b6cd236b15	Mariana Gita	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
720fd513-e1e5-4fc7-8714-31af5dfff2b2	Violeta António	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	29
7500352a-8eff-4a01-af3d-a5da7fbcf22c	Dercy Zimba	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
1ca61fab-6e0c-427d-b092-37ecc9af334c	Julia Sumbe	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
27a6143e-012b-460f-a916-d079250201aa	Ligia  Ernesto	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
f14e961c-3346-4c68-bd0d-e5ac6c256c7e	Rosa Nilda	f460430f-d842-40a4-8712-293ecb80546d	MM US	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	28
1a9a584f-f3e4-4568-8f17-8e74a6887b88	Alima Jamal Anza	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
56e284cb-42dd-45b2-9beb-6b70c4d20843	Ornela Ranito	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	10
e93b7be3-68cb-4dbc-84b7-ed453d87e580	Arsenia  Noe	f460430f-d842-40a4-8712-293ecb80546d	MM Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
c8bb6d01-26a7-4ef0-80fe-7567c79418af	Carlota Adelaide Langa	f460430f-d842-40a4-8712-293ecb80546d	MM Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
0ae15e38-fdf7-4d9c-af52-dcee05e595c2	Rosa Moises	f460430f-d842-40a4-8712-293ecb80546d	MM CPP HGM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
b29e74e3-e2b9-4aa9-964a-1405b1d70188	Rosa Celeste Chirrime	f460430f-d842-40a4-8712-293ecb80546d	Educador de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	7
d99a80eb-6fb9-4c24-b610-a468a848d016	Michela Alexandre	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	11
80b15ebb-19d3-4d46-a3f3-b6e3528aa040	Florinda Alexandre Jamisse	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
a6797599-ac8c-4e6e-9372-7177c3a29205	Lili Elias Manhique	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
a1dc9dc4-0e47-4072-b7b5-d659fd567b41	Zinaida Adriano Cossa	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
9072ac21-8dbe-421b-90ac-86e8f0b64681	Ana José Cossa	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
4aec9d13-d25c-4416-8980-903fa3b71b3c	Manuela Albino	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
26492d5e-c989-487c-a227-a90a8308c48d	Nafelina Jose Nhabomba	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	17
e3fe95a3-5922-4130-9e88-ca5f28fa9909	Ana Carlos	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
c7455afd-8816-4fe7-9c64-b0a18f3c57c9	Custodia Gilda Macheque	f460430f-d842-40a4-8712-293ecb80546d	MM CPN	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
33bcadb3-723e-404e-90eb-01c3f360659d	Lúcia Eva	f460430f-d842-40a4-8712-293ecb80546d	Super da US	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	8
09056788-f2ad-4ae9-a4a6-4dfba6b00fa4	Alira Francisco Nhamazane	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	4
0cab8415-aef0-475d-b1c2-b70628f34c54	Angelina Julio Sitoe	f460430f-d842-40a4-8712-293ecb80546d	Educador de CACUM	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	14
b9db37b0-bb55-4941-82d0-52809f2985b9	Lucrecia Joao Maxaeie	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	22
6f68cb08-cf54-40f0-bec3-0e724f398716	Maimuna Chamussidine  Ismael	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	22
2f4ed5e1-479a-4090-8d8d-1b4a4c5a7820	Lina Jaime	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
c2b0a759-4158-4f1a-92c8-cdd113accde1	Sonia David Nhaca	f460430f-d842-40a4-8712-293ecb80546d	MM Super  US	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	21
daf4ed66-055d-474b-b6ff-720de3153732	Ana Maria Chunguana	f460430f-d842-40a4-8712-293ecb80546d	MM Super Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
3eaf744e-8035-46da-a3a8-92b273965590	Percina  Joao Jossua Samo	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	23
88cd6300-b793-4e78-bfaa-60d9e9ff82e4	Ana Nilza Fabiao Djedje	f460430f-d842-40a4-8712-293ecb80546d	MM super Comun	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
6005002b-997f-4085-b598-004501c7c746	Clara Jorge	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
5a622321-1180-4bf2-8ffe-dc5c9c969dc7	Dercia Estevao Nhamuave	f460430f-d842-40a4-8712-293ecb80546d	MM CPP	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
42082177-1729-41dd-ab9a-1079a28140e4	Elisa Manganhela	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
82bb95f5-e15d-4fb0-9c8c-66834a02889f	Nilza Francisco Mahumane	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
e9f31b56-aba3-4ed1-b390-00bffa5656fe	Telma David	f460430f-d842-40a4-8712-293ecb80546d	MM SAAJ	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
d3be896b-0a74-4a5a-bd45-50c01fd63d5d	Thula Ernesto Nhane	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
4d0417c8-658f-4f2c-9d7c-8eaeed9e768f	Mariamo Agy	f460430f-d842-40a4-8712-293ecb80546d	MM Comunidade	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 10:48:41.598473+00	2025-11-18 10:48:41.598473+00	24
86c58f6c-d2cc-45fb-a4ae-6e380b84c617	Lizete César	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
18fd0ae2-3caf-4ff4-b95d-419d428829e6	Graciosa Pedro	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
589805bd-3b28-4ec8-a2bc-e3e0d1a23bd1	Veronica André Machuza	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
190ffb20-9c7d-4383-97d1-a12f63dfc035	Suzana Carmona Mulungo	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
fcca1df2-8b0c-44cd-80f4-53da31381c7f	Atalia Francisco	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
b1fd09fc-b900-4ee6-8052-1d9367b68cc8	Lidia Amos Bila	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
e9f95162-5e52-404c-82aa-b65a4489aab1	Victoria Nivalda Guila	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
23a9aca0-1b8d-4aff-a48d-a05d1b0036e1	Carlota Percina	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	25
628a9114-6feb-4ae3-a3db-a506c0d24113	Justina Luis	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
afcfa839-b523-4917-8824-1a55a6e3439d	Isaura Maria Muianga	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
68ac2443-e085-4e7e-8d20-e7234278a64b	Deolinda Julio	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	26
0fac668c-b769-442e-9b4d-bfbc65c7768a	Marcia Maria Domingos Mondlane	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
6fdabf6b-2bfa-4613-9624-b4aad508f757	Cacilda Antonio Massamba	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	25
c1c62083-aa3e-492a-86fc-a702ae8cda55	Elsa Fernando Joao	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
c6d073c1-126f-4ee3-8a64-5b259c97c7b0	Ancita Francisco M'malapo	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
c5dbe837-66de-440f-a6fd-46b34d8945b8	Palmira Vasco Chongo Malevo	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	20
da0f6899-28e6-4776-96d9-a04e7f4d6346	Chirle  Zaida Timane	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
77009d71-f339-4dfc-85c7-f2054c00e7b8	Janete Henriques Soares	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
9f67dcd3-4b84-45dc-b4cb-10b916ea0d55	Katia de Almeida	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
3894c2a3-f0ac-4fc3-bf8e-58650085e5d9	Luisa Sauginete Inguane	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
18c385fd-3f09-48c3-b242-88e24a1cf1d1	Isabel Antonio Natingui	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
c46cac2c-f591-49d4-99f3-0807a95b0c9a	Rofina Uaieva	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	11
4ec61ec9-0c7b-4650-9529-e293dfa88009	Argenia Moises Tembe	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
df04233a-dc15-4cc2-a150-6ad88bc1972f	Ilda Francisco	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
555f121f-9841-4ee4-bffd-23945246dbc0	Maria Dionila Chilaule	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	22
bc5bb7c6-6b6e-482b-a624-faa722adcfef	Silvia Januario Guilamba	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	27
32d89d2c-b3db-4996-ae67-aef5d46245e9	Joana Mucavele	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	27
512778c7-f190-4448-9068-5e8c28c2e241	Celina José Xirindza	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
0147f409-b631-4581-906b-6c4e47d931c1	Beatriz  David Mabjaia	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
f4ab9efd-78fa-43f2-811e-ef2aa115d559	Sheide Patricia	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
e63cc3c2-0c05-424a-a6a5-bf66db47db09	Ricardina Sonia Pondja	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
5b0ee23c-b8ba-46e6-89f0-51950a2a79e8	Leonor Cossa	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
9517365e-b27f-425c-bd0f-572ab86faf4f	Anastancia Jeremias Ndeve	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
b47171e3-f627-4cd1-963a-2e74112ace41	Virginia Julio Sumbi	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
6c2b7a21-d1a2-447c-8897-e91ba6e2424e	Yuniss Maida Matimele	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
a45295e8-ea0d-48d8-810c-b79121824b06	Angelica Zimba	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
578deced-e53c-4477-b15c-93dec1f2047b	Atália João Wamba	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
d66dba0d-e665-45dc-8d9d-32439ae03cdd	Filomena Ana Chissano	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
8cb3169f-4561-49c8-963b-41859b4f6687	Isefa Eugenia Tivane	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	2
b33649b0-3dab-44a2-8f01-93e5caf17a3f	Nelcia Mariza  Angelina Langa	05f95a39-f726-499c-94e6-1ff3f3028113	Mae Mentora Pediatria	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
301785d8-33ec-4f97-9887-3a7046a7ad17	Adelina Ruth	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
6d01e71e-1bee-4fdd-8ef5-6f67c7c1dd9a	Amelia Virgilio Cutchuio	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
8786490a-fa17-4947-ae54-5df09c8bdf7a	Cristina Matola	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	22
c47f4676-092a-4035-aa68-a4e21b0bf6db	Gloria Mavie	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
4eceffd3-ea67-45dd-8670-e39574010d7b	Hanifa Chichongue	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	25
b78d1b20-e65e-4ae0-8f49-8e3ac4f35bc6	Helio  Azarias Mabunda	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
8811a03f-59fc-4ff0-86c1-cbffa727f765	Isalda Mariamo Isaque	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
5b425fde-32b1-4ae0-9eb2-9d9ef392b73d	Judite Guilamba	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
028bb663-bcfb-4406-984a-5ef11aacf3a8	Julieta Alves	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
d5774016-488c-4230-982e-ac75fd73ef29	Linda Chirindza	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
8fac70d1-f174-4cc8-8dba-415ed1a16a5d	Manuel lourenço  Vilanculos	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
d778f4f7-6349-485a-8298-1fb9522948f9	Maria Da Paz	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	11
9b8775d2-b595-4869-a291-08043c0806bb	Monica Bila	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
f5c2a0b0-8998-4221-94f9-a32cc5e87ade	Nadino Abudo	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
bd1b929b-abdd-4f88-a0dc-0d5910b9503e	Sara Augusto Comé	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	26
6e76dd18-8ccf-433b-9d44-4c3b94a044cd	Alice Armando Cossa	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
541ee673-2f41-4cc4-b6e2-747fc54b905c	Salomão Alcides Nhaliginga	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
7fbfa272-2eac-4256-a4c1-45b68de81085	Albertina veronica Lucas	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
d7cc2ae4-e165-4ad3-a077-b5cd72e165f1	Angela Jose Chavanguane	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	2
1ce6a00a-248c-495c-91b2-d8d9533c7fac	Anifa Raul Armando	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	26
21eeac3b-ec09-44a4-8dff-540bcc7d3711	Azelia Da Cruz	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
ba0bf44c-d14c-42d4-b380-53e54d5e4e8f	Bernancia da Cruz	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
e5bb2f66-8bc0-4f10-87c7-b2f9c09c4055	Claudia Manhique Cossa	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
714d3cfc-dba5-45b4-b3ca-1126fc449ba3	Deolinda Varela	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
3d6eb079-ddae-4026-ad1c-0fda3cc67ec9	Ermelinda Ernesto Cumba	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
43cf3999-969d-4fe9-97bc-149c7fbc95aa	Ermelinda Paulino	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
196a43fd-9fa9-4320-a051-223e9cdeff3f	Esmenia  Raimundo Panguane	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	25
343a2f3f-ed94-4ddc-be91-98c523ed6509	Fatima  Alexandre Tivane	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	4
6223de78-33e1-49ba-a5ad-2729331c815d	Fernanda Muchanga	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
ebfd52ee-8584-42dd-b537-b57fae26287e	Gentileza Saúte	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	4
e6b2c684-9ad0-4deb-abf5-aea7e94597d7	Helena Raimundo	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
85c459f9-248f-4e0c-aa48-30b2adae7ea6	Hortencia Filimone Nhaanbungue	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
a097af94-599e-4eaa-9ded-02647963a4eb	Hortencia Manhiça	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
118444fa-1564-4da4-a529-839673f5bded	Joana Malua	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	11
a2a93480-6be3-44da-8fce-bb2041d98fd1	Julia Marta Nhanca	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
2c59cec0-45eb-44d6-805f-bae16ca6a1ea	Lizete Muchanga	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
7291aa8f-ad05-4c72-9b45-493653d0508b	Marta Jacinto Macuacua	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
d87bf2ea-aa67-4300-b655-5bd9ae22ce81	Maura Manhique	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
414e25e5-bfee-4d8a-b051-5614aff9f5a9	Neusia Baltazar Magumane	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	22
b6b535d3-9770-4e82-afc2-870e97d25bee	Nylza Santos Sijauane	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
c2369167-a35c-4416-b04c-57b3666026a9	Rosa Carlos	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
657513cc-ec69-4066-aba5-79cf9dbc2941	Salima Samuel Raimundo	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
0c4b93e4-c0f3-4d47-80ac-9ba477a3edd3	Sandra Pedro Mulhamule	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
79d82169-aded-43f5-a47a-9219cdb25312	Sheila Zunguze	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
e0a97d84-3c1c-4844-b2a9-8aa8a82a2b9f	Suzana Rafael	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
fe5d6b3f-e46f-41d8-a641-91a450b1842a	Victoria Tivane	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
91d74389-2da7-43b0-b299-c5997ac039ab	Aida Campira	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	36
0f0b39a7-db19-4c16-9309-55105f05cfa7	Carla Alberto Zandamela	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	36
cf590cd6-16fa-4ca1-821c-57d346cf1095	Emilia Chume	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	36
bdbbf382-0bc0-4dc5-b315-341e985b0ad7	Rosalina Chilengue	573b3946-fd09-4eda-acd1-3b98feac05ec	Oficial da Tosse	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	36
75a1330b-4394-4a57-b7f9-1933a5e6eb6d	Alberto Fafetine Júnior	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
7545e9e7-2ff4-4a4e-9a81-93214f64722c	Ivan Alberto Matchavane	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
2fadb9f2-de5f-4625-9c8e-88262dcf8069	Lucrécia Mário Tsembane	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	2
c35281f2-0978-47bc-b9a4-7f22d10bcee7	Melita Francisco Bila	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	36
c5ab3dcb-a586-48bb-8ac9-8165e3e76acd	Teresa  Filipe Ubisse Malhaele	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
2f69dfd0-ee5c-4681-a007-b7bf3b583c40	Simbarashe Luisa Henore Amosse	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
ebc1f40a-e9fd-43ad-9264-09a6edb3677f	Marta Stela Simeão Maposse  Zitha	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
3fcafbae-1071-4652-96bc-61ecc720aa4b	Edna Rogério Muhosse	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
b19aa5c2-0bc1-4d02-8915-ef69746501fa	Maria Rosa Julio	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
2d763aeb-c372-45a9-bd46-48545f2c06fe	Carla Luisa Maposse Vilanculo	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
1af28445-9db1-4870-ac62-a77f6fecf398	Carlos Casmiro Nandja	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	26
a5c1ab64-7bf9-4c29-9622-f99e61d0cb2a	Manuel Cojeta	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
2cc330df-174f-404a-9a22-5fb0f7252d58	Nercio  Januário  Massange	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
f93ce9da-d259-4dbb-8132-945e3554480d	Mercia Nhantumbo	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
785fbaae-8c3a-45be-8e78-d37d623eb06f	Emília Abílio Maguele	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
5ed3f8aa-69a3-4d0d-81d4-c9f32c68f642	Arenia Jéssica Massingue	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
db61b950-37d8-441f-b865-aa1fc665a8e7	Gilda Eugénio Chauque Culhe	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
4dbfc198-afdc-4491-9a69-8b7a26a5b369	Michela Karina Chipanela	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
13f9a3e4-0f45-4a7d-b465-510e8446accb	Atalia Mendonça Chapo	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	27
786013f2-4227-4a7b-a878-9f858b81a2af	Nirsa Rafa Júlio Zevo	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	22
41104ae1-0c9c-4433-ad8f-0000dbd276ac	Teresinha Joana Mapepa Bila	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
1b78a4c4-6982-481c-82f1-570d65c1e01f	Enia Guida De Assunção José	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
27c9fe48-3a11-492d-8d7a-e83dba0163f7	Danilo Manuel Magaia	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
3e92c076-b174-462c-8431-2588b1f51d66	Cristina Safura Eduardo Munete	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
f3078ff3-6d57-4031-bea0-638bb79b62b0	Tânia Anselmo Foquiço	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
34fc8b76-3537-46d9-a9e2-b178ce9d963e	Sidónio Nélio Elias Cumbe	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
0eb06d1c-1859-4b97-9941-1e14df8b7f5d	Helena Ernesto Mucavele	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
a5b6ebb5-35a2-4dc2-9fb9-fc61078b4da6	Judite Alfredo Muianga	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	20
d98b36de-5094-4ce7-8ead-6ee8a82c9b7a	Carla da Conceição Tinga	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
f34f5e2c-b195-4c52-a3b1-f943d932b9c2	Vanildo Alberto Machava	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
c6c65957-4a4b-4736-825a-b604bbb8f664	Gerónimo Orlando Magenge	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	11
cb0086d0-a213-4304-aac1-76d11e44caf8	Adonaldina Armando Cobisse	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	4
ffe23cd1-dda0-4171-aa3b-4f5e55ddf107	Munira Issufo Suleimane	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
f87113bf-e769-4107-8f59-ebbf70a66167	Maria da Graça Domingos Mazive	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
511fbd80-4b25-4184-b99f-c4791574d890	Nelson Hortência Maunde	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	25
16b75c5e-8f6e-4043-a894-0c0340a5ee68	Anucha Américo Langa	e88e4840-2c12-4a97-be86-f4c1619a7883	Archivists	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
77c55d5e-9b14-49ca-a9df-60a088f55e94	Helia  Hermelinda Dinis Jovo	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
f3367f0f-fbd1-4b3e-9a64-8a4b2e9c1bbb	Angela Martins Manjate	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	27
8b158adf-124a-43a5-8bbc-9fd3c04d1b9d	Celia Rosa Francisco	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
81d22583-9ee6-4623-b863-cf7b0d224d08	Julia Quendo	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
f0506224-32d6-415e-a36a-229d9ff5e039	Lucrecia Yotasse Dinis Muianga	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
3ded6db8-2085-4ae6-96b8-94699ece8846	Henrique Macitela	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
d6618a31-3d2d-48b6-bd3f-f018e46b781d	Nilza Mariza Jaime Novela	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	2
40e7f1ae-9afe-4c26-a134-594f5cad834d	Berta Eugénio Custema	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	2
b5bb3beb-956a-4497-b1dd-fd4355120a23	Celia Marnelene Bavo	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
399f7eb2-8747-4225-b589-67784188d4e9	Esperanca  Semiao Buce	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	22
8b553321-9845-4f5c-8bbb-1de5debcfc83	Luisa Miranda Simeão	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	20
c06692a6-aa95-436c-8114-7ed1ef7365e7	Ossifo Zecas Inácio	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
10adf556-5ade-4a0f-841c-9fddb7bb5a73	David Baptista Santana	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	26
e4d560d0-38b5-42bb-b99a-d0adac038af3	Serafina Machaussane	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
7471a770-ff72-45e6-a20e-f40684d089f7	Suzete Jessica Mongane	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	37
6627ee1c-22ef-4d52-be98-ac0ff51bdf4d	Delfina Sara Samussone	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	37
816cf28c-6df7-4b3b-b498-ca625f5ece0c	Julieta Clemente Tivane	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	37
5ba62ff8-71f5-4913-ac30-b0e655928f2a	Nelson Jorge Como	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	11
ed3c533f-aa1a-4958-84b2-c37ae15dea7d	Tania Melenia Americo Machava	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
b22ea10d-c53b-4734-a9f4-786af4cd9451	Dirceu Rafael Ventura,	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
1a1ab8ab-26e2-41d5-979d-f994457f5a8f	Hacita Moreira	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
98286c2e-aa2e-4be8-839c-eb5bddc2d584	Sara Deborah	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
a54a1eaa-aea4-4efe-9cc8-78629fa636d6	Izis Valdência Eusébio Mupelo	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
891a18b0-a195-471a-b405-52156a12f518	Zubaida Kadir Mussa	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
1eb67679-138a-4162-b2d6-dc205a03f1f3	Juvencio Mateus Uane	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
6cd4a9fe-0151-4b6f-8cad-c84f914451a2	Jorge Cesar Wate	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
0f87a1ab-8c7b-4960-a04f-d1f3a61e6d5b	Nelson Chembene	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
eefd8965-01ad-4661-a6e8-51006e02045d	Sheila Virgilio Mavie	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
47b182ef-7ede-412f-a251-228e653e3734	Alice Hermano Manjate	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
0269f28b-8fd6-428a-9625-abc8b10e94e9	Ermelinda Sonia Fernando	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
d506feda-45ef-4026-9694-9ae8575bda72	Mane Jorge Julio Langa	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
8f205822-2c5b-48d4-a170-8bf891131e5b	Anastancia  Mariana Tembe	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	4
20701390-1fec-4525-a2e2-85f22e9862f1	Noemia Lourenço Mugabe	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
ee536ef1-a329-43f0-8aba-15bea00fcd88	Isabel Bento Cuna	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Administrative Assistants	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
95bad819-c283-4b35-9675-882c5d589763	Jessica Sónia Cuambe	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
5724cc10-7d5a-4912-bcae-6bd303278fe1	Cezartina Lihahe Magenge	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
a43f59a3-cbda-4de8-a1fe-aeb911eda99d	Eulanda Jorge Malanzele	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	24
a45c9b01-6119-4b09-b38d-cac332df87ef	Ana António Mambo	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
5a438ebb-d447-4f58-9408-df86aa1bcb9c	Gervasio Elias Nhaliveu	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	4
b9d05924-4353-4620-b4a3-b018a71258b1	Célia Daniel Taque	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
d6412461-01df-4ba5-a050-eef263d97467	Lucia Langa	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
33d429fd-eb78-4dd0-a01d-268c88d5e5a5	Malena Reginaldo Muchanga	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Flebotomistas	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
f1c9f111-c18d-48ff-a206-cbd1256bd6d7	Bento Alberto Chonfer	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Tecnhician	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
74966119-0d0c-452e-a23d-8b4b653ca551	Denia Fernando Bila	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Tecnhician	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
fa050dc4-0e53-4fee-9828-f7c378f70eb7	Ludovina Alexandre António	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Tecnhician	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
25d84b30-d72f-473e-9888-758d1d01188d	Sheila Maria Daniel Nhachengo	636e8fe0-8fff-45b3-84cf-0dc00ce48c1f	Lab Tecnhician	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
bc5c2577-36f3-4c6a-aed5-bfed8a5be151	Simão  Elias Jamisse	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	28
96cb7f96-986a-4658-8f18-8a92efd82e62	Teotónio Giselio Bnto Siuéia	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
bac7294f-ca37-4d44-bdbf-c04c20caed38	Simaura Nivaldo Maposse	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
694f83a2-c1b7-4be0-bb31-834e9c5218eb	Celsa Armando Pambo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
19731818-3d86-49e5-8e7e-609ff465cb86	Mario  Abrao Nhauche	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	30
dadf78d2-0be4-4291-bf1c-667b965d112b	Noémia Noé Feninguemanje	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
5e49ad9b-4754-4050-bca9-cf26fc91e571	Clotilde Virginia Muianga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	9
a14e5067-cb45-4cf3-9f1a-074445d6e270	Constantino Massango	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
65236fa5-d3be-4df2-bf69-a53ef42dc484	Laura Armando Uelissene	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	4
b3ecc8cb-1b47-4c9e-b433-549bc999e30b	Leonilda Inácio Sambolelo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	7
c5e3696b-5a98-4e17-9ddf-64dba2df947f	Salomão José Da Graça Langa	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	11
0c1b9906-950b-4812-b872-c92c2427be24	Narciso Luís Baloi	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	19
3c01d8a1-a7b2-4e3f-be5d-e33632807c12	Eunice Albino Manangule	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	21
798071df-fbfb-4e66-935b-01b43e4b366b	Dercia Carlota	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	29
7ca19a69-b8c7-4bd1-85b1-b60e22e25def	Narciso Lourenço Macamo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
bff75ca4-0e39-4372-8af3-16c2a1652fd7	Maria Milene dos Santos Virgilio Mosso	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	16
fe842e05-1b4d-4dc6-9b14-eca2f04460cd	Lizy Manuel	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
d47fba37-e862-4f1c-8824-6c92dd610fb4	Rahema Mateus Novela	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
27ee623c-7850-4815-a54d-136104bc7d98	Baltromeu Macaringue	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	24.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	34
a43425ba-a6f6-4358-ad9d-d09115d94562	Eugenia Pascoal	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	12
381cdb9c-f1bf-4ead-adbc-31be787dc70a	Hagira Francisco Salatiel Cuinhane	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	17
a8900b8a-50ab-4077-8500-78075327fb54	Neusa Milagre Matusse	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	10
371f3fc3-3b34-4bd5-bf2a-8f0ca07367f7	Adelina Abílio António Artur	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	6
74ef5081-8da7-440b-9a41-9a215c806172	Enia Candido Pondja Matenga	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	3
e0112230-09b2-4919-bbea-8160d0470458	Rosa Ernesto Banze	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	22
5c94eee7-c39f-4840-ae0b-ee3cedcb4986	Rute Arlindo Tala	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	2
4a74592b-46f8-4916-a40d-ad7159e09712	Celeste Vasco Chaúque	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	14
65384b8f-b62a-4654-9fff-2e7489531a7c	Ruthe Samuel Novela	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	5
1647a91b-3c08-437e-abc2-66d8dd975e3d	Leodmila Rebeca Mabessa	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	23
24249629-36ea-41bd-af9c-1ccfc4568a76	Fernando Tuaibo Phiri	ebb399be-befe-4e8a-b2d5-3eef5db65888	Case Manager	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	20
2aec6740-df1b-4d2b-95d6-e49aac795868	Gilda Alfredo Mutimucuio	ebb399be-befe-4e8a-b2d5-3eef5db65888	Distric Psychologist	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	34
9c3e423a-2b87-4da3-bb70-02399fd314b4	Mobina Alanguir Tarmahomed Katchi	ebb399be-befe-4e8a-b2d5-3eef5db65888	Distric Psychologist	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	32
7a6b1b8b-8f56-4cda-a80e-ef49bc59c5f0	Salily Charzade Valgy Giva	ebb399be-befe-4e8a-b2d5-3eef5db65888	Distric Psychologist	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	33
b934fe4a-6296-4ef8-b35b-1d773b79a77b	Vanda Irene Macondzo	ebb399be-befe-4e8a-b2d5-3eef5db65888	Distric Psychologist	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	31
f6d48506-7710-45ef-994b-cf498343abe8	Chelsea Carlota Ludmila Manjate	ebb399be-befe-4e8a-b2d5-3eef5db65888	Distric Psychologist	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	35
d4236a30-2698-481d-9197-ae6fcfca2e6d	Joaquim José Manuel	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	20
27249ffe-370e-4c8e-91bf-e933d20b8eee	Xavier Bernardo Quive	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	27
4daebfa1-a2a1-4b1d-966f-8df059a95a0b	Lucia Esperança Zacaria Mataca	ebb399be-befe-4e8a-b2d5-3eef5db65888	Field Supervisor	18.00	161fb8a7-2530-4881-bbf0-bf59eb899357	active	2025-11-18 14:30:22.72715+00	2025-11-18 14:30:22.72715+00	8
dbbc2b71-dee8-4f7b-8f3e-df6f380048b9	Colaborador Teste	d4be1c0a-e79b-473a-bb51-54080880b04e	Test Worker	18.00	cccccccc-cccc-cccc-cccc-cccccccccccc	active	2025-11-18 14:54:10.542832+00	2025-11-18 15:10:14.413457+00	33
\.


--
-- Name: distrito_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.distrito_id_seq', 10, true);


--
-- Name: provincia_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.provincia_id_seq', 7, true);


--
-- Name: unidade_sanitaria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.unidade_sanitaria_id_seq', 38, true);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: distrito distrito_nome_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.distrito
    ADD CONSTRAINT distrito_nome_key UNIQUE (nome);


--
-- Name: distrito distrito_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.distrito
    ADD CONSTRAINT distrito_pkey PRIMARY KEY (id);


--
-- Name: holidays holidays_holiday_date_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.holidays
    ADD CONSTRAINT holidays_holiday_date_key UNIQUE (holiday_date);


--
-- Name: holidays holidays_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.holidays
    ADD CONSTRAINT holidays_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: provincia provincia_nome_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provincia
    ADD CONSTRAINT provincia_nome_key UNIQUE (nome);


--
-- Name: provincia provincia_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provincia
    ADD CONSTRAINT provincia_pkey PRIMARY KEY (id);


--
-- Name: sectors sectors_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sectors
    ADD CONSTRAINT sectors_name_key UNIQUE (name);


--
-- Name: sectors sectors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sectors
    ADD CONSTRAINT sectors_pkey PRIMARY KEY (id);


--
-- Name: settings settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_pkey PRIMARY KEY (id);


--
-- Name: unidade_sanitaria unidade_sanitaria_nome_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidade_sanitaria
    ADD CONSTRAINT unidade_sanitaria_nome_key UNIQUE (nome);


--
-- Name: unidade_sanitaria unidade_sanitaria_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidade_sanitaria
    ADD CONSTRAINT unidade_sanitaria_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: vacation_request_history vacation_request_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_request_history
    ADD CONSTRAINT vacation_request_history_pkey PRIMARY KEY (id);


--
-- Name: vacation_requests vacation_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_requests
    ADD CONSTRAINT vacation_requests_pkey PRIMARY KEY (id);


--
-- Name: workers workers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_pkey PRIMARY KEY (id);


--
-- Name: idx_audit_entity_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_entity_id ON public.audit_logs USING btree (entity_id);


--
-- Name: idx_audit_entity_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_entity_type ON public.audit_logs USING btree (entity_type);


--
-- Name: idx_notifications_read; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notifications_read ON public.notifications USING btree (read);


--
-- Name: idx_notifications_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notifications_user ON public.notifications USING btree (user_id);


--
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- Name: idx_vacation_period; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_vacation_period ON public.vacation_requests USING btree (start_date, end_date);


--
-- Name: idx_vacation_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_vacation_status ON public.vacation_requests USING btree (status);


--
-- Name: idx_vacation_worker; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_vacation_worker ON public.vacation_requests USING btree (worker_id);


--
-- Name: idx_workers_health_unit; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_workers_health_unit ON public.workers USING btree (health_unit_id);


--
-- Name: idx_workers_sector; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_workers_sector ON public.workers USING btree (sector_id);


--
-- Name: idx_workers_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_workers_status ON public.workers USING btree (status);


--
-- Name: distrito trg_distrito_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_distrito_updated BEFORE UPDATE ON public.distrito FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: holidays trg_holidays_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_holidays_updated BEFORE UPDATE ON public.holidays FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: notifications trg_notifications_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_notifications_updated BEFORE UPDATE ON public.notifications FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: provincia trg_provincia_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_provincia_updated BEFORE UPDATE ON public.provincia FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: sectors trg_sectors_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_sectors_updated BEFORE UPDATE ON public.sectors FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: unidade_sanitaria trg_unidade_sanitaria_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_unidade_sanitaria_updated BEFORE UPDATE ON public.unidade_sanitaria FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: users trg_users_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_users_updated BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vacation_requests trg_vacations_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_vacations_updated BEFORE UPDATE ON public.vacation_requests FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: workers trg_workers_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_workers_updated BEFORE UPDATE ON public.workers FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: unidade_sanitaria unidade_sanitaria_distrito_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidade_sanitaria
    ADD CONSTRAINT unidade_sanitaria_distrito_id_fkey FOREIGN KEY (distrito_id) REFERENCES public.distrito(id) ON DELETE RESTRICT;


--
-- Name: unidade_sanitaria unidade_sanitaria_provincia_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidade_sanitaria
    ADD CONSTRAINT unidade_sanitaria_provincia_id_fkey FOREIGN KEY (provincia_id) REFERENCES public.provincia(id) ON DELETE RESTRICT;


--
-- Name: users users_worker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES public.workers(id) ON DELETE SET NULL;


--
-- Name: vacation_request_history vacation_request_history_performed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_request_history
    ADD CONSTRAINT vacation_request_history_performed_by_fkey FOREIGN KEY (performed_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: vacation_request_history vacation_request_history_vacation_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_request_history
    ADD CONSTRAINT vacation_request_history_vacation_request_id_fkey FOREIGN KEY (vacation_request_id) REFERENCES public.vacation_requests(id) ON DELETE CASCADE;


--
-- Name: vacation_requests vacation_requests_approver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_requests
    ADD CONSTRAINT vacation_requests_approver_id_fkey FOREIGN KEY (approver_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: vacation_requests vacation_requests_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_requests
    ADD CONSTRAINT vacation_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: vacation_requests vacation_requests_worker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vacation_requests
    ADD CONSTRAINT vacation_requests_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES public.workers(id) ON DELETE CASCADE;


--
-- Name: workers workers_health_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_health_unit_id_fkey FOREIGN KEY (health_unit_id) REFERENCES public.unidade_sanitaria(id) ON DELETE RESTRICT;


--
-- Name: workers workers_sector_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_sector_id_fkey FOREIGN KEY (sector_id) REFERENCES public.sectors(id) ON DELETE RESTRICT;


--
-- Name: workers workers_supervisor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_supervisor_id_fkey FOREIGN KEY (supervisor_id) REFERENCES public.workers(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict QAZluPEWAYfTrhfs0sbM76WtpOBWYj51SGNcnFUeAbLP1GancJZMqBJbyeJJ28Y

