--
-- PostgreSQL database dump
--

\restrict eCbTH5JMbCNAqQqb3obhJJgwrYG8ri2KmFw0R4H9rzH5tLNJBSxCM5Pq3DfbsTv

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


--
-- Name: brand_processes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brand_processes (
    id integer NOT NULL,
    brand_id integer NOT NULL,
    process_id integer NOT NULL,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: brand_processes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brand_processes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: brand_processes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brand_processes_id_seq OWNED BY public.brand_processes.id;


--
-- Name: brands; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands (
    id integer NOT NULL,
    brand_code character varying(40) NOT NULL,
    name character varying(120) NOT NULL,
    description text,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: brands_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: brands_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_id_seq OWNED BY public.brands.id;


--
-- Name: coverage_requirements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coverage_requirements (
    id integer NOT NULL,
    operating_rule_id integer NOT NULL,
    day_of_week integer NOT NULL,
    min_coverage integer NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: coverage_requirements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.coverage_requirements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: coverage_requirements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.coverage_requirements_id_seq OWNED BY public.coverage_requirements.id;


--
-- Name: employee_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_assignments (
    id integer NOT NULL,
    employee_id integer NOT NULL,
    brand_process_id integer NOT NULL,
    effective_start_date date NOT NULL,
    effective_end_date date,
    status character varying(20) NOT NULL,
    allocated_workload integer NOT NULL,
    max_workload integer NOT NULL,
    is_primary boolean NOT NULL,
    notes character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: employee_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employee_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employee_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employee_assignments_id_seq OWNED BY public.employee_assignments.id;


--
-- Name: employee_availability; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_availability (
    id integer NOT NULL,
    employee_id integer NOT NULL,
    date date NOT NULL,
    is_available boolean NOT NULL,
    availability_type character varying(40) NOT NULL,
    reason text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: employee_availability_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employee_availability_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employee_availability_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employee_availability_id_seq OWNED BY public.employee_availability.id;


--
-- Name: employee_comp_offs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_comp_offs (
    id integer NOT NULL,
    employee_id integer NOT NULL,
    comp_off_date date NOT NULL,
    reason text,
    status character varying(30) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: employee_comp_offs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employee_comp_offs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employee_comp_offs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employee_comp_offs_id_seq OWNED BY public.employee_comp_offs.id;


--
-- Name: employee_leaves; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_leaves (
    id integer NOT NULL,
    employee_id integer NOT NULL,
    leave_type character varying(60) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    reason text,
    status character varying(30) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: employee_leaves_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employee_leaves_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employee_leaves_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employee_leaves_id_seq OWNED BY public.employee_leaves.id;


--
-- Name: employee_weekly_offs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_weekly_offs (
    id integer NOT NULL,
    employee_id integer NOT NULL,
    day_of_week integer NOT NULL,
    effective_start_date date NOT NULL,
    effective_end_date date,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: employee_weekly_offs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employee_weekly_offs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employee_weekly_offs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employee_weekly_offs_id_seq OWNED BY public.employee_weekly_offs.id;


--
-- Name: employees; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employees (
    id integer NOT NULL,
    employee_code character varying(40) NOT NULL,
    name character varying(120) NOT NULL,
    email character varying(150) NOT NULL,
    contact_number character varying(30),
    designation character varying(100) NOT NULL,
    pod_id integer,
    joining_date date NOT NULL,
    last_working_date date,
    employment_status character varying(20) NOT NULL,
    default_max_workload integer NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: employees_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employees_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employees_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employees_id_seq OWNED BY public.employees.id;


--
-- Name: operating_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.operating_rules (
    id integer NOT NULL,
    brand_process_id integer NOT NULL,
    mon boolean NOT NULL,
    tue boolean NOT NULL,
    wed boolean NOT NULL,
    thu boolean NOT NULL,
    fri boolean NOT NULL,
    sat boolean NOT NULL,
    sun boolean NOT NULL,
    works_on_public_holidays boolean NOT NULL,
    min_coverage integer NOT NULL,
    effective_start_date date NOT NULL,
    effective_end_date date,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: operating_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.operating_rules_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: operating_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.operating_rules_id_seq OWNED BY public.operating_rules.id;


--
-- Name: pods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pods (
    id integer NOT NULL,
    pod_code character varying(40) NOT NULL,
    name character varying(120) NOT NULL,
    description text,
    lead_employee_id integer,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: pods_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pods_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pods_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pods_id_seq OWNED BY public.pods.id;


--
-- Name: processes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.processes (
    id integer NOT NULL,
    process_code character varying(40) NOT NULL,
    name character varying(120) NOT NULL,
    description text,
    incompatible_group character varying(60),
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: processes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.processes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: processes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.processes_id_seq OWNED BY public.processes.id;


--
-- Name: public_holidays; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.public_holidays (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    holiday_date date NOT NULL,
    description text,
    applicable_calendar character varying(80) NOT NULL,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: public_holidays_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.public_holidays_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: public_holidays_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.public_holidays_id_seq OWNED BY public.public_holidays.id;


--
-- Name: roster_change_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roster_change_history (
    id integer NOT NULL,
    roster_id integer NOT NULL,
    roster_entry_id integer,
    employee_id integer,
    change_type character varying(60) NOT NULL,
    changed_field character varying(80),
    previous_value text,
    new_value text,
    reason text,
    changed_by character varying(120),
    created_at timestamp with time zone NOT NULL
);


--
-- Name: roster_change_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roster_change_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roster_change_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roster_change_history_id_seq OWNED BY public.roster_change_history.id;


--
-- Name: roster_conflicts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roster_conflicts (
    id integer NOT NULL,
    roster_id integer NOT NULL,
    conflict_type character varying(80) NOT NULL,
    severity character varying(20) NOT NULL,
    conflict_date date,
    employee_id integer,
    brand_id integer,
    process_id integer,
    brand_process_id integer,
    required_coverage integer NOT NULL,
    actual_coverage integer NOT NULL,
    missing_coverage integer NOT NULL,
    explanation text NOT NULL,
    resolution_status character varying(30) NOT NULL,
    resolved_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: roster_conflicts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roster_conflicts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roster_conflicts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roster_conflicts_id_seq OWNED BY public.roster_conflicts.id;


--
-- Name: roster_entries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roster_entries (
    id integer NOT NULL,
    roster_id integer NOT NULL,
    employee_id integer NOT NULL,
    roster_date date NOT NULL,
    status character varying(40) NOT NULL,
    shift_name character varying(60) NOT NULL,
    total_workload integer NOT NULL,
    notes text,
    is_manually_edited boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: roster_entries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roster_entries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roster_entries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roster_entries_id_seq OWNED BY public.roster_entries.id;


--
-- Name: roster_entry_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roster_entry_assignments (
    id integer NOT NULL,
    roster_entry_id integer NOT NULL,
    brand_process_id integer NOT NULL,
    employee_assignment_id integer,
    allocated_workload integer NOT NULL,
    is_backup boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: roster_entry_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roster_entry_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roster_entry_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roster_entry_assignments_id_seq OWNED BY public.roster_entry_assignments.id;


--
-- Name: rosters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rosters (
    id integer NOT NULL,
    name character varying(150) NOT NULL,
    month integer NOT NULL,
    year integer NOT NULL,
    scope character varying(30) NOT NULL,
    scope_id integer,
    version integer NOT NULL,
    parent_roster_id integer,
    status character varying(30) NOT NULL,
    generated_by character varying(120),
    validated_at timestamp with time zone,
    published_at timestamp with time zone,
    notes text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: rosters_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rosters_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rosters_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rosters_id_seq OWNED BY public.rosters.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(150) NOT NULL,
    name character varying(120) NOT NULL,
    password_hash character varying(255) NOT NULL,
    role character varying(50) NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: brand_processes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brand_processes ALTER COLUMN id SET DEFAULT nextval('public.brand_processes_id_seq'::regclass);


--
-- Name: brands id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands ALTER COLUMN id SET DEFAULT nextval('public.brands_id_seq'::regclass);


--
-- Name: coverage_requirements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coverage_requirements ALTER COLUMN id SET DEFAULT nextval('public.coverage_requirements_id_seq'::regclass);


--
-- Name: employee_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_assignments ALTER COLUMN id SET DEFAULT nextval('public.employee_assignments_id_seq'::regclass);


--
-- Name: employee_availability id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_availability ALTER COLUMN id SET DEFAULT nextval('public.employee_availability_id_seq'::regclass);


--
-- Name: employee_comp_offs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_comp_offs ALTER COLUMN id SET DEFAULT nextval('public.employee_comp_offs_id_seq'::regclass);


--
-- Name: employee_leaves id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_leaves ALTER COLUMN id SET DEFAULT nextval('public.employee_leaves_id_seq'::regclass);


--
-- Name: employee_weekly_offs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_weekly_offs ALTER COLUMN id SET DEFAULT nextval('public.employee_weekly_offs_id_seq'::regclass);


--
-- Name: employees id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees ALTER COLUMN id SET DEFAULT nextval('public.employees_id_seq'::regclass);


--
-- Name: operating_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.operating_rules ALTER COLUMN id SET DEFAULT nextval('public.operating_rules_id_seq'::regclass);


--
-- Name: pods id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pods ALTER COLUMN id SET DEFAULT nextval('public.pods_id_seq'::regclass);


--
-- Name: processes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.processes ALTER COLUMN id SET DEFAULT nextval('public.processes_id_seq'::regclass);


--
-- Name: public_holidays id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.public_holidays ALTER COLUMN id SET DEFAULT nextval('public.public_holidays_id_seq'::regclass);


--
-- Name: roster_change_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_change_history ALTER COLUMN id SET DEFAULT nextval('public.roster_change_history_id_seq'::regclass);


--
-- Name: roster_conflicts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts ALTER COLUMN id SET DEFAULT nextval('public.roster_conflicts_id_seq'::regclass);


--
-- Name: roster_entries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entries ALTER COLUMN id SET DEFAULT nextval('public.roster_entries_id_seq'::regclass);


--
-- Name: roster_entry_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entry_assignments ALTER COLUMN id SET DEFAULT nextval('public.roster_entry_assignments_id_seq'::regclass);


--
-- Name: rosters id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rosters ALTER COLUMN id SET DEFAULT nextval('public.rosters_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alembic_version (version_num) FROM stdin;
b46749af07f8
\.


--
-- Data for Name: brand_processes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.brand_processes (id, brand_id, process_id, status, created_at, updated_at) FROM stdin;
1	1	1	active	2026-12-10 20:07:36.683985+05:30	2026-12-10 20:07:36.683985+05:30
2	1	2	active	2026-12-10 20:07:36.689124+05:30	2026-12-10 20:07:36.689124+05:30
3	1	3	active	2026-12-10 20:07:36.690635+05:30	2026-12-10 20:07:36.690635+05:30
4	1	5	active	2026-12-10 20:07:36.693783+05:30	2026-12-10 20:07:36.693783+05:30
5	2	1	active	2026-12-10 20:07:36.7615+05:30	2026-12-10 20:07:36.7615+05:30
6	2	2	active	2026-12-10 20:07:36.763537+05:30	2026-12-10 20:07:36.763537+05:30
7	2	4	active	2026-12-10 20:07:36.765692+05:30	2026-12-10 20:07:36.765692+05:30
8	3	1	active	2026-12-10 20:07:36.788423+05:30	2026-12-10 20:07:36.788423+05:30
9	3	2	active	2026-12-10 20:07:36.797981+05:30	2026-12-10 20:07:36.797981+05:30
10	3	3	active	2026-12-10 20:07:36.807167+05:30	2026-12-10 20:07:36.807167+05:30
11	3	4	active	2026-12-10 20:07:36.816178+05:30	2026-12-10 20:07:36.816178+05:30
12	4	1	active	2026-12-10 20:07:36.825368+05:30	2026-12-10 20:07:36.825368+05:30
13	4	3	active	2026-12-10 20:07:36.833815+05:30	2026-12-10 20:07:36.833815+05:30
14	4	4	active	2026-12-10 20:07:36.843178+05:30	2026-12-10 20:07:36.843178+05:30
15	5	1	active	2026-12-10 20:07:36.851883+05:30	2026-12-10 20:07:36.851883+05:30
16	5	2	active	2026-12-10 20:07:36.853877+05:30	2026-12-10 20:07:36.853877+05:30
17	5	3	active	2026-12-10 20:07:36.856723+05:30	2026-12-10 20:07:36.856723+05:30
18	6	1	active	2026-12-10 20:07:36.878405+05:30	2026-12-10 20:07:36.878405+05:30
19	6	2	active	2026-12-10 20:07:36.88737+05:30	2026-12-10 20:07:36.88737+05:30
20	6	3	active	2026-12-10 20:07:36.895231+05:30	2026-12-10 20:07:36.895231+05:30
21	6	4	active	2026-12-10 20:07:36.904809+05:30	2026-12-10 20:07:36.904809+05:30
22	7	1	active	2026-12-10 20:07:36.914051+05:30	2026-12-10 20:07:36.914051+05:30
23	7	2	active	2026-12-10 20:07:36.92309+05:30	2026-12-10 20:07:36.92309+05:30
24	8	1	active	2026-12-10 20:07:36.930623+05:30	2026-12-10 20:07:36.930623+05:30
25	8	3	active	2026-12-10 20:07:36.940034+05:30	2026-12-10 20:07:36.940034+05:30
26	9	1	active	2026-12-10 20:07:36.949159+05:30	2026-12-10 20:07:36.949159+05:30
27	9	2	active	2026-12-10 20:07:36.951244+05:30	2026-12-10 20:07:36.951244+05:30
28	9	3	active	2026-12-10 20:07:36.953384+05:30	2026-12-10 20:07:36.953384+05:30
29	9	4	active	2026-12-10 20:07:36.955853+05:30	2026-12-10 20:07:36.955853+05:30
30	10	1	active	2026-12-10 20:07:36.991677+05:30	2026-12-10 20:07:36.991677+05:30
31	10	2	active	2026-12-10 20:07:36.994184+05:30	2026-12-10 20:07:36.994184+05:30
32	10	3	active	2026-12-10 20:07:36.995807+05:30	2026-12-10 20:07:36.995807+05:30
33	10	4	active	2026-12-10 20:07:36.997805+05:30	2026-12-10 20:07:36.997805+05:30
\.


--
-- Data for Name: brands; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.brands (id, brand_code, name, description, status, created_at, updated_at) FROM stdin;
1	BRD-001	AuraSkin	Clean skincare & botanicals (Single-resource brand).	active	2026-12-10 20:07:36.656675+05:30	2026-12-10 20:07:36.656675+05:30
2	BRD-002	VelvetBrew	Specialty artisan coffee subscriptions (Single-resource brand).	active	2026-12-10 20:07:36.661187+05:30	2026-12-10 20:07:36.661187+05:30
3	BRD-003	PeakStride	Performance running footwear (Single-resource brand).	active	2026-12-10 20:07:36.663199+05:30	2026-12-10 20:07:36.663199+05:30
4	BRD-004	LumaHome	Minimalist smart home lighting (Single-resource brand).	active	2026-12-10 20:07:36.664198+05:30	2026-12-10 20:07:36.664198+05:30
5	BRD-005	NourishBite	Functional plant-based snacks (Single-resource brand).	active	2026-12-10 20:07:36.666199+05:30	2026-12-10 20:07:36.666199+05:30
6	BRD-006	ZenThread	Sustainable organic loungewear (Single-resource brand).	active	2026-12-10 20:07:36.667199+05:30	2026-12-10 20:07:36.667199+05:30
7	BRD-007	BoltGear	Modular travel & tech accessories (Single-resource brand).	active	2026-12-10 20:07:36.669284+05:30	2026-12-10 20:07:36.669284+05:30
8	BRD-008	PurePaws	Holistic pet nutrition & care (Single-resource brand).	active	2026-12-10 20:07:36.671283+05:30	2026-12-10 20:07:36.671283+05:30
9	BRD-009	VerveWear	High-volume athleisure D2C brand (Multi-resource brand).	active	2026-12-10 20:07:36.672808+05:30	2026-12-10 20:07:36.672808+05:30
10	BRD-010	GlamCraft	Flagship beauty & cosmetics marketplace (Multi-resource shared-process brand).	active	2026-12-10 20:07:36.673807+05:30	2026-12-10 20:07:36.673807+05:30
\.


--
-- Data for Name: coverage_requirements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.coverage_requirements (id, operating_rule_id, day_of_week, min_coverage, created_at, updated_at) FROM stdin;
1	30	0	3	2026-12-10 20:07:37.002709+05:30	2026-12-10 20:07:37.002709+05:30
\.


--
-- Data for Name: employee_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employee_assignments (id, employee_id, brand_process_id, effective_start_date, effective_end_date, status, allocated_workload, max_workload, is_primary, notes, created_at, updated_at) FROM stdin;
1	2	1	2026-01-01	\N	active	35	100	t	Single-resource AuraSkin owner	2026-12-10 20:07:36.743001+05:30	2026-12-10 20:07:36.743001+05:30
2	2	2	2026-01-01	\N	active	25	100	t	Single-resource AuraSkin owner	2026-12-10 20:07:36.752416+05:30	2026-12-10 20:07:36.752416+05:30
3	2	3	2026-01-01	\N	active	20	100	t	Single-resource AuraSkin owner	2026-12-10 20:07:36.755931+05:30	2026-12-10 20:07:36.755931+05:30
4	2	4	2026-01-01	\N	active	20	100	t	Sole VIP Concierge qualified resource	2026-12-10 20:07:36.758438+05:30	2026-12-10 20:07:36.758438+05:30
5	3	5	2026-01-01	\N	active	40	100	t	Single-resource VelvetBrew owner	2026-12-10 20:07:36.779368+05:30	2026-12-10 20:07:36.779368+05:30
6	3	6	2026-01-01	\N	active	30	100	t	Single-resource VelvetBrew owner	2026-12-10 20:07:36.782358+05:30	2026-12-10 20:07:36.782358+05:30
7	3	7	2026-01-01	\N	active	30	100	t	Single-resource VelvetBrew owner	2026-12-10 20:07:36.786413+05:30	2026-12-10 20:07:36.786413+05:30
8	4	8	2026-01-01	\N	active	35	100	t	Single-resource PeakStride owner	2026-12-10 20:07:36.79478+05:30	2026-12-10 20:07:36.79478+05:30
9	4	9	2026-01-01	\N	active	25	100	t	Single-resource PeakStride owner	2026-12-10 20:07:36.805079+05:30	2026-12-10 20:07:36.805079+05:30
10	4	10	2026-01-01	\N	active	20	100	t	Single-resource PeakStride owner	2026-12-10 20:07:36.814185+05:30	2026-12-10 20:07:36.814185+05:30
11	4	11	2026-01-01	\N	active	20	100	t	Single-resource PeakStride owner	2026-12-10 20:07:36.822271+05:30	2026-12-10 20:07:36.822271+05:30
12	5	12	2026-01-01	\N	active	40	100	t	Single-resource LumaHome owner	2026-12-10 20:07:36.831819+05:30	2026-12-10 20:07:36.831819+05:30
13	5	13	2026-01-01	\N	active	30	100	t	Single-resource LumaHome owner	2026-12-10 20:07:36.840995+05:30	2026-12-10 20:07:36.840995+05:30
14	5	14	2026-01-01	\N	active	30	100	t	Single-resource LumaHome owner	2026-12-10 20:07:36.849348+05:30	2026-12-10 20:07:36.849348+05:30
15	6	15	2026-01-01	\N	active	50	100	t	Single-resource NourishBite owner	2026-12-10 20:07:36.868589+05:30	2026-12-10 20:07:36.868589+05:30
16	6	16	2026-01-01	\N	active	25	100	t	Single-resource NourishBite owner	2026-12-10 20:07:36.872262+05:30	2026-12-10 20:07:36.872262+05:30
17	6	17	2026-01-01	\N	active	25	100	t	Single-resource NourishBite owner	2026-12-10 20:07:36.876405+05:30	2026-12-10 20:07:36.876405+05:30
18	14	18	2026-01-01	\N	active	35	100	t	Single-resource ZenThread owner	2026-12-10 20:07:36.885114+05:30	2026-12-10 20:07:36.885114+05:30
19	14	19	2026-01-01	\N	active	25	100	t	Single-resource ZenThread owner	2026-12-10 20:07:36.893225+05:30	2026-12-10 20:07:36.893225+05:30
20	14	20	2026-01-01	\N	active	20	100	t	Single-resource ZenThread owner	2026-12-10 20:07:36.903246+05:30	2026-12-10 20:07:36.903246+05:30
21	14	21	2026-01-01	\N	active	20	100	t	Single-resource ZenThread owner	2026-12-10 20:07:36.912025+05:30	2026-12-10 20:07:36.912025+05:30
22	9	22	2026-01-01	\N	active	30	100	t	Multi-brand assignment (BoltGear)	2026-12-10 20:07:36.920559+05:30	2026-12-10 20:07:36.920559+05:30
23	9	23	2026-01-01	\N	active	20	100	t	Multi-brand assignment (BoltGear)	2026-12-10 20:07:36.928598+05:30	2026-12-10 20:07:36.928598+05:30
24	9	24	2026-01-01	\N	active	30	100	t	Multi-brand assignment (PurePaws)	2026-12-10 20:07:36.938025+05:30	2026-12-10 20:07:36.938025+05:30
25	9	25	2026-01-01	\N	active	20	100	t	Multi-brand assignment (PurePaws)	2026-12-10 20:07:36.946159+05:30	2026-12-10 20:07:36.946159+05:30
26	15	26	2026-01-01	\N	active	60	100	t	VerveWear CS primary	2026-12-10 20:07:36.971827+05:30	2026-12-10 20:07:36.971827+05:30
27	15	29	2026-01-01	\N	active	30	100	t	VerveWear NDR primary	2026-12-10 20:07:36.974495+05:30	2026-12-10 20:07:36.974495+05:30
28	18	26	2026-01-01	\N	active	70	100	t	VerveWear CS shared	2026-12-10 20:07:36.977513+05:30	2026-12-10 20:07:36.977513+05:30
29	20	26	2026-01-01	\N	active	60	100	t	VerveWear CS shared	2026-12-10 20:07:36.980513+05:30	2026-12-10 20:07:36.980513+05:30
30	17	27	2026-01-01	\N	active	70	100	t	VerveWear ACC dedicated	2026-12-10 20:07:36.984026+05:30	2026-12-10 20:07:36.984026+05:30
31	16	28	2026-01-01	\N	active	70	100	t	VerveWear Retention dedicated	2026-12-10 20:07:36.986572+05:30	2026-12-10 20:07:36.986572+05:30
32	19	29	2026-01-01	\N	active	60	100	t	VerveWear NDR shared	2026-12-10 20:07:36.989676+05:30	2026-12-10 20:07:36.989676+05:30
33	25	30	2026-01-01	\N	active	60	100	t	GlamCraft CS lead specialist	2026-12-10 20:07:37.050679+05:30	2026-12-10 20:07:37.050679+05:30
34	28	30	2026-01-01	\N	active	60	100	t	GlamCraft CS shared	2026-12-10 20:07:37.054826+05:30	2026-12-10 20:07:37.054826+05:30
35	29	30	2026-01-01	\N	active	60	100	t	GlamCraft CS shared	2026-12-10 20:07:37.058756+05:30	2026-12-10 20:07:37.058756+05:30
36	30	30	2026-01-01	\N	active	60	100	t	GlamCraft CS shared	2026-12-10 20:07:37.061831+05:30	2026-12-10 20:07:37.061831+05:30
37	26	31	2026-01-01	\N	active	60	100	t	GlamCraft ACC specialist	2026-12-10 20:07:37.065087+05:30	2026-12-10 20:07:37.065087+05:30
38	27	32	2026-01-01	\N	active	60	100	t	GlamCraft Retention specialist	2026-12-10 20:07:37.069347+05:30	2026-12-10 20:07:37.069347+05:30
39	31	33	2026-01-01	\N	active	60	100	t	GlamCraft NDR specialist	2026-12-10 20:07:37.072393+05:30	2026-12-10 20:07:37.072393+05:30
40	32	31	2026-01-01	\N	active	50	100	f	GlamCraft ACC secondary/backup	2026-12-10 20:07:37.075397+05:30	2026-12-10 20:07:37.075397+05:30
41	33	32	2026-01-01	\N	active	50	100	f	GlamCraft Retention secondary/backup	2026-12-10 20:07:37.078392+05:30	2026-12-10 20:07:37.078392+05:30
42	34	30	2026-01-01	\N	active	50	100	f	GlamCraft CS floater/backup	2026-12-10 20:07:37.082582+05:30	2026-12-10 20:07:37.082582+05:30
43	1	1	2026-01-01	\N	active	30	100	f	Pod Alpha Lead CS backup	2026-12-10 20:07:37.085115+05:30	2026-12-10 20:07:37.085115+05:30
44	7	7	2026-01-01	\N	active	40	100	f	Pod Alpha NDR backup	2026-12-10 20:07:37.089133+05:30	2026-12-10 20:07:37.089133+05:30
45	8	5	2026-01-01	\N	active	40	100	f	Pod Alpha CS backup	2026-12-10 20:07:37.092291+05:30	2026-12-10 20:07:37.092291+05:30
46	10	2	2026-01-01	\N	active	40	100	f	Pod Alpha ACC backup	2026-12-10 20:07:37.095309+05:30	2026-12-10 20:07:37.095309+05:30
47	11	1	2026-01-01	\N	active	40	100	f	Senior escalation CS backup	2026-12-10 20:07:37.09843+05:30	2026-12-10 20:07:37.09843+05:30
48	13	26	2026-01-01	\N	active	30	100	f	Pod Beta Lead CS backup	2026-12-10 20:07:37.102743+05:30	2026-12-10 20:07:37.102743+05:30
49	21	27	2026-01-01	\N	active	40	100	f	Multi-brand ACC backup	2026-12-10 20:07:37.105743+05:30	2026-12-10 20:07:37.105743+05:30
50	21	31	2026-01-01	\N	active	30	100	f	Multi-brand ACC backup	2026-12-10 20:07:37.109727+05:30	2026-12-10 20:07:37.109727+05:30
51	22	28	2026-01-01	\N	active	40	100	f	Pod Beta Retention backup	2026-12-10 20:07:37.112123+05:30	2026-12-10 20:07:37.112123+05:30
52	24	30	2026-01-01	\N	active	30	100	f	Pod Gamma Lead CS backup	2026-12-10 20:07:37.116225+05:30	2026-12-10 20:07:37.116225+05:30
\.


--
-- Data for Name: employee_availability; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employee_availability (id, employee_id, date, is_available, availability_type, reason, created_at, updated_at) FROM stdin;
1	19	2026-12-16	f	unavailable	Mandatory compliance training workshop	2026-12-10 20:07:37.264364+05:30	2026-12-10 20:07:37.264364+05:30
\.


--
-- Data for Name: employee_comp_offs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employee_comp_offs (id, employee_id, comp_off_date, reason, status, created_at, updated_at) FROM stdin;
1	26	2026-12-12	Compensatory off for Black Friday weekend coverage	Approved	2026-12-10 20:07:37.252096+05:30	2026-12-10 20:07:37.252096+05:30
\.


--
-- Data for Name: employee_leaves; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employee_leaves (id, employee_id, leave_type, start_date, end_date, reason, status, created_at, updated_at) FROM stdin;
1	18	Planned Leave	2026-12-14	2026-12-15	Family function	Approved	2026-12-10 20:07:37.230465+05:30	2026-12-10 20:07:37.230465+05:30
2	29	Sick Leave	2026-12-18	2026-12-18	Medical appointment	Approved	2026-12-10 20:07:37.2362+05:30	2026-12-10 20:07:37.2362+05:30
3	4	Planned Leave	2026-12-22	2026-12-23	Personal travel	Pending	2026-12-10 20:07:37.239734+05:30	2026-12-10 20:07:37.239734+05:30
4	16	Casual Leave	2026-12-28	2026-12-29	Year-end travel	Pending	2026-12-10 20:07:37.242142+05:30	2026-12-10 20:07:37.242142+05:30
\.


--
-- Data for Name: employee_weekly_offs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employee_weekly_offs (id, employee_id, day_of_week, effective_start_date, effective_end_date, status, created_at, updated_at) FROM stdin;
1	1	6	2026-01-01	\N	active	2026-12-10 20:07:37.128347+05:30	2026-12-10 20:07:37.128347+05:30
2	2	6	2026-01-01	\N	active	2026-12-10 20:07:37.134154+05:30	2026-12-10 20:07:37.134154+05:30
3	3	2	2026-01-01	\N	active	2026-12-10 20:07:37.136173+05:30	2026-12-10 20:07:37.136173+05:30
4	4	6	2026-01-01	\N	active	2026-12-10 20:07:37.138801+05:30	2026-12-10 20:07:37.138801+05:30
5	5	6	2026-01-01	\N	active	2026-12-10 20:07:37.141333+05:30	2026-12-10 20:07:37.141333+05:30
6	6	1	2026-01-01	\N	active	2026-12-10 20:07:37.142996+05:30	2026-12-10 20:07:37.142996+05:30
7	7	3	2026-01-01	\N	active	2026-12-10 20:07:37.14499+05:30	2026-12-10 20:07:37.14499+05:30
8	8	4	2026-01-01	\N	active	2026-12-10 20:07:37.147483+05:30	2026-12-10 20:07:37.147483+05:30
9	9	6	2026-01-01	\N	active	2026-12-10 20:07:37.150355+05:30	2026-12-10 20:07:37.150355+05:30
10	10	5	2026-01-01	\N	active	2026-12-10 20:07:37.152577+05:30	2026-12-10 20:07:37.152577+05:30
11	11	6	2026-01-01	\N	active	2026-12-10 20:07:37.154607+05:30	2026-12-10 20:07:37.154607+05:30
12	13	6	2026-01-01	\N	active	2026-12-10 20:07:37.156944+05:30	2026-12-10 20:07:37.156944+05:30
13	14	6	2026-01-01	\N	active	2026-12-10 20:07:37.159178+05:30	2026-12-10 20:07:37.159178+05:30
14	15	2	2026-01-01	\N	active	2026-12-10 20:07:37.162425+05:30	2026-12-10 20:07:37.162425+05:30
15	16	6	2026-01-01	\N	active	2026-12-10 20:07:37.163955+05:30	2026-12-10 20:07:37.163955+05:30
16	17	1	2026-01-01	\N	active	2026-12-10 20:07:37.16695+05:30	2026-12-10 20:07:37.16695+05:30
17	18	3	2026-01-01	\N	active	2026-12-10 20:07:37.169049+05:30	2026-12-10 20:07:37.169049+05:30
18	19	6	2026-01-01	\N	active	2026-12-10 20:07:37.171177+05:30	2026-12-10 20:07:37.171177+05:30
19	20	0	2026-01-01	\N	active	2026-12-10 20:07:37.173329+05:30	2026-12-10 20:07:37.173329+05:30
20	21	4	2026-01-01	\N	active	2026-12-10 20:07:37.17638+05:30	2026-12-10 20:07:37.17638+05:30
21	22	5	2026-01-01	\N	active	2026-12-10 20:07:37.178555+05:30	2026-12-10 20:07:37.178555+05:30
22	24	6	2026-01-01	\N	active	2026-12-10 20:07:37.18093+05:30	2026-12-10 20:07:37.18093+05:30
23	25	1	2026-01-01	\N	active	2026-12-10 20:07:37.183439+05:30	2026-12-10 20:07:37.183439+05:30
24	26	2	2026-01-01	\N	active	2026-12-10 20:07:37.186051+05:30	2026-12-10 20:07:37.186051+05:30
25	27	6	2026-01-01	\N	active	2026-12-10 20:07:37.187447+05:30	2026-12-10 20:07:37.187447+05:30
26	28	3	2026-01-01	\N	active	2026-12-10 20:07:37.190868+05:30	2026-12-10 20:07:37.190868+05:30
27	29	4	2026-01-01	\N	active	2026-12-10 20:07:37.191866+05:30	2026-12-10 20:07:37.191866+05:30
28	30	5	2026-01-01	\N	active	2026-12-10 20:07:37.19516+05:30	2026-12-10 20:07:37.19516+05:30
29	31	0	2026-01-01	\N	active	2026-12-10 20:07:37.19716+05:30	2026-12-10 20:07:37.19716+05:30
30	32	6	2026-01-01	\N	active	2026-12-10 20:07:37.1988+05:30	2026-12-10 20:07:37.1988+05:30
31	33	6	2026-01-01	\N	active	2026-12-10 20:07:37.202295+05:30	2026-12-10 20:07:37.202295+05:30
32	34	2	2026-01-01	\N	active	2026-12-10 20:07:37.204437+05:30	2026-12-10 20:07:37.204437+05:30
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employees (id, employee_code, name, email, contact_number, designation, pod_id, joining_date, last_working_date, employment_status, default_max_workload, created_at, updated_at) FROM stdin;
1	EMP-001	Aarav Sharma	aarav.sharma@datastraw.com	+91-9810000001	Pod Lead - CX	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.548612+05:30	2026-12-10 20:07:36.548612+05:30
2	EMP-002	Priya Nair	priya.nair@datastraw.com	+91-9810000002	Senior CX Specialist	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.555132+05:30	2026-12-10 20:07:36.555132+05:30
3	EMP-003	Rohan Verma	rohan.verma@datastraw.com	+91-9810000003	CX Executive	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.558308+05:30	2026-12-10 20:07:36.558308+05:30
4	EMP-004	Ananya Iyer	ananya.iyer@datastraw.com	+91-9810000004	CX Executive	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.560395+05:30	2026-12-10 20:07:36.560395+05:30
5	EMP-005	Kabir Mehta	kabir.mehta@datastraw.com	+91-9810000005	Retention Specialist	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.562395+05:30	2026-12-10 20:07:36.562395+05:30
6	EMP-006	Sneha Kulkarni	sneha.kulkarni@datastraw.com	+91-9810000006	CX Executive	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.56446+05:30	2026-12-10 20:07:36.56446+05:30
7	EMP-007	Vikram Joshi	vikram.joshi@datastraw.com	+91-9810000007	NDR Specialist	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.565777+05:30	2026-12-10 20:07:36.565777+05:30
8	EMP-008	Meera Pillai	meera.pillai@datastraw.com	+91-9810000008	CX Executive	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.56894+05:30	2026-12-10 20:07:36.56894+05:30
9	EMP-009	Arjun Rao	arjun.rao@datastraw.com	+91-9810000009	Multi-Brand Specialist	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.570944+05:30	2026-12-10 20:07:36.570944+05:30
10	EMP-010	Divya Menon	divya.menon@datastraw.com	+91-9810000010	ACC Specialist	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.573315+05:30	2026-12-10 20:07:36.573315+05:30
11	EMP-011	Nikhil Kapoor	nikhil.kapoor@datastraw.com	+91-9810000011	VIP Escalation Lead	1	2025-06-01	\N	active	100	2026-12-10 20:07:36.575656+05:30	2026-12-10 20:07:36.575656+05:30
12	EMP-033	Ritu Saxena	ritu.saxena@datastraw.com	+91-9810000033	Former CX Associate	1	2025-01-15	2026-10-31	inactive	100	2026-12-10 20:07:36.578269+05:30	2026-12-10 20:07:36.578269+05:30
13	EMP-012	Siddharth Malhotra	siddharth.m@datastraw.com	+91-9810000012	Pod Lead - Growth	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.579284+05:30	2026-12-10 20:07:36.579284+05:30
14	EMP-013	Kavya Deshmukh	kavya.deshmukh@datastraw.com	+91-9810000013	Senior CX Specialist	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.581423+05:30	2026-12-10 20:07:36.581423+05:30
15	EMP-014	Aditya Bansal	aditya.bansal@datastraw.com	+91-9810000014	CX Executive	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.583975+05:30	2026-12-10 20:07:36.583975+05:30
16	EMP-015	Neha Agarwal	neha.agarwal@datastraw.com	+91-9810000015	Retention Specialist	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.586053+05:30	2026-12-10 20:07:36.586053+05:30
17	EMP-016	Pranav Tiwari	pranav.tiwari@datastraw.com	+91-9810000016	ACC Specialist	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.588566+05:30	2026-12-10 20:07:36.588566+05:30
18	EMP-017	Ishita Roy	ishita.roy@datastraw.com	+91-9810000017	CX Executive	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.590937+05:30	2026-12-10 20:07:36.590937+05:30
19	EMP-018	Karan Bhatia	karan.bhatia@datastraw.com	+91-9810000018	NDR Specialist	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.592937+05:30	2026-12-10 20:07:36.592937+05:30
20	EMP-019	Pooja Hegde	pooja.hegde@datastraw.com	+91-9810000019	CX Executive	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.593941+05:30	2026-12-10 20:07:36.593941+05:30
21	EMP-020	Manish Sinha	manish.sinha@datastraw.com	+91-9810000020	Multi-Brand Specialist	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.595935+05:30	2026-12-10 20:07:36.595935+05:30
22	EMP-021	Tanvi Gokhale	tanvi.gokhale@datastraw.com	+91-9810000021	CX Executive	2	2025-06-01	\N	active	100	2026-12-10 20:07:36.598905+05:30	2026-12-10 20:07:36.598905+05:30
23	EMP-034	Deepak Chawla	deepak.chawla@datastraw.com	+91-9810000034	Former NDR Associate	2	2025-01-15	2026-10-31	inactive	100	2026-12-10 20:07:36.601122+05:30	2026-12-10 20:07:36.601122+05:30
24	EMP-022	Devika Krishnan	devika.k@datastraw.com	+91-9810000022	Pod Lead - Scale	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.602411+05:30	2026-12-10 20:07:36.602411+05:30
25	EMP-023	Harsh Vardhan	harsh.vardhan@datastraw.com	+91-9810000023	Senior CX Specialist	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.604454+05:30	2026-12-10 20:07:36.604454+05:30
26	EMP-024	Rhea Dsouza	rhea.dsouza@datastraw.com	+91-9810000024	ACC Specialist	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.606439+05:30	2026-12-10 20:07:36.606439+05:30
27	EMP-025	Gaurav Sethi	gaurav.sethi@datastraw.com	+91-9810000025	Retention Specialist	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.609402+05:30	2026-12-10 20:07:36.609402+05:30
28	EMP-026	Shruti Mishra	shruti.mishra@datastraw.com	+91-9810000026	CX Executive	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.610948+05:30	2026-12-10 20:07:36.610948+05:30
29	EMP-027	Varun Chatterjee	varun.c@datastraw.com	+91-9810000027	CX Executive	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.613933+05:30	2026-12-10 20:07:36.613933+05:30
30	EMP-028	Nandini Bose	nandini.bose@datastraw.com	+91-9810000028	CX Executive	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.615137+05:30	2026-12-10 20:07:36.615137+05:30
31	EMP-029	Yashwant Patil	yashwant.patil@datastraw.com	+91-9810000029	NDR Specialist	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.617461+05:30	2026-12-10 20:07:36.617461+05:30
32	EMP-030	Kritika Sen	kritika.sen@datastraw.com	+91-9810000030	CX Executive	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.620052+05:30	2026-12-10 20:07:36.620052+05:30
33	EMP-031	Tushar Jain	tushar.jain@datastraw.com	+91-9810000031	Retention Specialist	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.622116+05:30	2026-12-10 20:07:36.622116+05:30
34	EMP-032	Alisha Khan	alisha.khan@datastraw.com	+91-9810000032	CX Executive	3	2025-06-01	\N	active	100	2026-12-10 20:07:36.6241+05:30	2026-12-10 20:07:36.6241+05:30
\.


--
-- Data for Name: operating_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.operating_rules (id, brand_process_id, mon, tue, wed, thu, fri, sat, sun, works_on_public_holidays, min_coverage, effective_start_date, effective_end_date, status, created_at, updated_at) FROM stdin;
1	1	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.711846+05:30	2026-12-10 20:07:36.711846+05:30
2	2	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.719173+05:30	2026-12-10 20:07:36.719173+05:30
3	3	t	t	t	t	t	f	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.722617+05:30	2026-12-10 20:07:36.722617+05:30
4	4	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.725127+05:30	2026-12-10 20:07:36.725127+05:30
5	5	t	t	t	t	t	t	t	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.769408+05:30	2026-12-10 20:07:36.769408+05:30
6	6	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.772381+05:30	2026-12-10 20:07:36.772381+05:30
7	7	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.775887+05:30	2026-12-10 20:07:36.775887+05:30
8	8	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.79178+05:30	2026-12-10 20:07:36.79178+05:30
9	9	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.800473+05:30	2026-12-10 20:07:36.800473+05:30
10	10	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.810178+05:30	2026-12-10 20:07:36.810178+05:30
11	11	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.819258+05:30	2026-12-10 20:07:36.819258+05:30
12	12	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.82849+05:30	2026-12-10 20:07:36.82849+05:30
13	13	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.837457+05:30	2026-12-10 20:07:36.837457+05:30
14	14	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.846235+05:30	2026-12-10 20:07:36.846235+05:30
15	15	t	t	t	t	t	t	t	t	1	2026-01-01	\N	active	2026-12-10 20:07:36.859861+05:30	2026-12-10 20:07:36.859861+05:30
16	16	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.862919+05:30	2026-12-10 20:07:36.862919+05:30
17	17	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.866095+05:30	2026-12-10 20:07:36.866095+05:30
18	18	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.881582+05:30	2026-12-10 20:07:36.881582+05:30
19	19	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.89046+05:30	2026-12-10 20:07:36.89046+05:30
20	20	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.898943+05:30	2026-12-10 20:07:36.898943+05:30
21	21	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.908873+05:30	2026-12-10 20:07:36.908873+05:30
22	22	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.917655+05:30	2026-12-10 20:07:36.917655+05:30
23	23	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.925582+05:30	2026-12-10 20:07:36.925582+05:30
24	24	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.933757+05:30	2026-12-10 20:07:36.933757+05:30
25	25	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.943148+05:30	2026-12-10 20:07:36.943148+05:30
26	26	t	t	t	t	t	t	t	t	2	2026-01-01	\N	active	2026-12-10 20:07:36.959109+05:30	2026-12-10 20:07:36.959109+05:30
27	27	t	t	t	t	t	t	t	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.961128+05:30	2026-12-10 20:07:36.961128+05:30
28	28	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.964661+05:30	2026-12-10 20:07:36.964661+05:30
29	29	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:36.968706+05:30	2026-12-10 20:07:36.968706+05:30
30	30	t	t	t	t	t	t	t	t	2	2026-01-01	\N	active	2026-12-10 20:07:37.001191+05:30	2026-12-10 20:07:37.001191+05:30
31	31	t	t	t	t	t	t	t	f	1	2026-01-01	\N	active	2026-12-10 20:07:37.00895+05:30	2026-12-10 20:07:37.00895+05:30
32	32	t	t	t	t	t	t	f	f	1	2026-01-01	\N	active	2026-12-10 20:07:37.01196+05:30	2026-12-10 20:07:37.01196+05:30
33	33	t	t	t	t	t	t	t	f	1	2026-01-01	\N	active	2026-12-10 20:07:37.014331+05:30	2026-12-10 20:07:37.014331+05:30
\.


--
-- Data for Name: pods; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pods (id, pod_code, name, description, lead_employee_id, status, created_at, updated_at) FROM stdin;
1	POD-01	Pod Alpha - Core CX	Handles primary D2C skincare, coffee, and wellness brands.	1	active	2026-12-10 20:07:36.531579+05:30	2026-12-10 20:07:36.6262+05:30
2	POD-02	Pod Beta - Growth & Retention	Handles high-velocity apparel, home, and nutrition brands.	13	active	2026-12-10 20:07:36.53709+05:30	2026-12-10 20:07:36.6262+05:30
3	POD-03	Pod Gamma - Scale & Logistics	Handles multi-resource enterprise D2C accounts and NDR operations.	24	active	2026-12-10 20:07:36.540089+05:30	2026-12-10 20:07:36.6262+05:30
\.


--
-- Data for Name: processes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.processes (id, process_code, name, description, incompatible_group, status, created_at, updated_at) FROM stdin;
1	PROC-CS	Customer Support	Omnichannel ticket, chat, and voice customer support.	\N	active	2026-12-10 20:07:36.633817+05:30	2026-12-10 20:07:36.633817+05:30
2	PROC-ACC	Abandoned Cart Conversion	Proactive outreach to recover abandoned checkout carts.	\N	active	2026-12-10 20:07:36.638934+05:30	2026-12-10 20:07:36.638934+05:30
3	PROC-RET	Retention	Repeat purchase campaigns, subscription saves, and win-back flows.	\N	active	2026-12-10 20:07:36.640437+05:30	2026-12-10 20:07:36.640437+05:30
4	PROC-NDR	NDR Management	Non-delivery report resolution and courier reattempt coordination.	\N	active	2026-12-10 20:07:36.642533+05:30	2026-12-10 20:07:36.642533+05:30
5	PROC-VIP	VIP Concierge	Dedicated high-value order concierge handled by specialized leads.	\N	active	2026-12-10 20:07:36.645593+05:30	2026-12-10 20:07:36.645593+05:30
\.


--
-- Data for Name: public_holidays; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.public_holidays (id, name, holiday_date, description, applicable_calendar, status, created_at, updated_at) FROM stdin;
1	Christmas Day	2026-12-25	National public holiday - applies to non-holiday brands only.	National	active	2026-12-10 20:07:37.211446+05:30	2026-12-10 20:07:37.211446+05:30
2	New Year Day	2027-01-01	Global New Year public holiday.	National	active	2026-12-10 20:07:37.215471+05:30	2026-12-10 20:07:37.215471+05:30
3	Republic Day	2027-01-26	National holiday in India.	National	active	2026-12-10 20:07:37.218112+05:30	2026-12-10 20:07:37.218112+05:30
\.


--
-- Data for Name: roster_change_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roster_change_history (id, roster_id, roster_entry_id, employee_id, change_type, changed_field, previous_value, new_value, reason, changed_by, created_at) FROM stdin;
1	1	\N	\N	generated	status	\N	Draft	Generated December 2026 roster (company scope) for 32 employees.	System Seed	2026-12-10 20:07:39.08773+05:30
2	1	\N	\N	validated	status	Draft	Draft	Validation completed: 25 hard conflict(s), 281 soft warning(s).	System Seed	2026-12-10 20:07:39.395406+05:30
3	1	\N	\N	validated	status	Draft	Draft	Validation completed: 25 hard conflict(s), 0 soft warning(s).	System	2026-12-10 20:17:52.764744+05:30
\.


--
-- Data for Name: roster_conflicts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roster_conflicts (id, roster_id, conflict_type, severity, conflict_date, employee_id, brand_id, process_id, brand_process_id, required_coverage, actual_coverage, missing_coverage, explanation, resolution_status, resolved_at, created_at, updated_at) FROM stdin;
307	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-01	6	5	1	15	1	0	1	NourishBite - Customer Support on 2026-12-01 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
308	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-01	6	5	2	16	1	0	1	NourishBite - Abandoned Cart Conversion on 2026-12-01 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
309	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-01	6	5	3	17	1	0	1	NourishBite - Retention on 2026-12-01 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
310	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-02	3	2	2	6	1	0	1	VelvetBrew - Abandoned Cart Conversion on 2026-12-02 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
311	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-07	31	10	4	33	1	0	1	GlamCraft - NDR Management on 2026-12-07 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
312	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-08	6	5	1	15	1	0	1	NourishBite - Customer Support on 2026-12-08 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
313	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-08	6	5	2	16	1	0	1	NourishBite - Abandoned Cart Conversion on 2026-12-08 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
314	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-08	6	5	3	17	1	0	1	NourishBite - Retention on 2026-12-08 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
315	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-09	3	2	2	6	1	0	1	VelvetBrew - Abandoned Cart Conversion on 2026-12-09 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
316	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-14	31	10	4	33	1	0	1	GlamCraft - NDR Management on 2026-12-14 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
317	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-15	6	5	1	15	1	0	1	NourishBite - Customer Support on 2026-12-15 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
318	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-15	6	5	2	16	1	0	1	NourishBite - Abandoned Cart Conversion on 2026-12-15 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
319	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-15	6	5	3	17	1	0	1	NourishBite - Retention on 2026-12-15 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
320	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-16	3	2	2	6	1	0	1	VelvetBrew - Abandoned Cart Conversion on 2026-12-16 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
321	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-16	\N	9	4	29	1	0	1	VerveWear - NDR Management on 2026-12-16 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
322	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-21	31	10	4	33	1	0	1	GlamCraft - NDR Management on 2026-12-21 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
323	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-22	6	5	1	15	1	0	1	NourishBite - Customer Support on 2026-12-22 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
324	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-22	6	5	2	16	1	0	1	NourishBite - Abandoned Cart Conversion on 2026-12-22 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
325	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-22	6	5	3	17	1	0	1	NourishBite - Retention on 2026-12-22 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
326	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-23	3	2	2	6	1	0	1	VelvetBrew - Abandoned Cart Conversion on 2026-12-23 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
327	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-28	31	10	4	33	1	0	1	GlamCraft - NDR Management on 2026-12-28 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
328	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-29	6	5	1	15	1	0	1	NourishBite - Customer Support on 2026-12-29 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
329	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-29	6	5	2	16	1	0	1	NourishBite - Abandoned Cart Conversion on 2026-12-29 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
330	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-29	6	5	3	17	1	0	1	NourishBite - Retention on 2026-12-29 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
331	1	NO_AVAILABLE_EMPLOYEES	hard	2026-12-30	3	2	2	6	1	0	1	VelvetBrew - Abandoned Cart Conversion on 2026-12-30 requires 1 employee(s), but only 0 assigned (gap: 1).	Open	\N	2026-12-10 20:17:52.76928+05:30	2026-12-10 20:17:52.76928+05:30
\.


--
-- Data for Name: roster_entries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roster_entries (id, roster_id, employee_id, roster_date, status, shift_name, total_workload, notes, is_manually_edited, created_at, updated_at) FROM stdin;
1	1	1	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.361449+05:30	2026-12-10 20:07:37.361449+05:30
2	1	2	2026-12-01	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.368579+05:30	2026-12-10 20:07:37.368579+05:30
3	1	3	2026-12-01	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.368579+05:30	2026-12-10 20:07:37.368579+05:30
4	1	4	2026-12-01	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.377895+05:30	2026-12-10 20:07:37.377895+05:30
5	1	5	2026-12-01	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.380409+05:30	2026-12-10 20:07:37.380409+05:30
6	1	6	2026-12-01	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.382119+05:30	2026-12-10 20:07:37.382119+05:30
7	1	7	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.384775+05:30	2026-12-10 20:07:37.384775+05:30
8	1	8	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.38579+05:30	2026-12-10 20:07:37.38579+05:30
9	1	9	2026-12-01	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.387054+05:30	2026-12-10 20:07:37.387054+05:30
10	1	10	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.388053+05:30	2026-12-10 20:07:37.388053+05:30
11	1	11	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.390069+05:30	2026-12-10 20:07:37.390069+05:30
12	1	13	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.391566+05:30	2026-12-10 20:07:37.391566+05:30
13	1	14	2026-12-01	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.39261+05:30	2026-12-10 20:07:37.39261+05:30
14	1	15	2026-12-01	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.393644+05:30	2026-12-10 20:07:37.393644+05:30
15	1	16	2026-12-01	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.396742+05:30	2026-12-10 20:07:37.396742+05:30
16	1	17	2026-12-01	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.398228+05:30	2026-12-10 20:07:37.398228+05:30
17	1	18	2026-12-01	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.400725+05:30	2026-12-10 20:07:37.400725+05:30
18	1	19	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.40242+05:30	2026-12-10 20:07:37.40242+05:30
19	1	20	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.403446+05:30	2026-12-10 20:07:37.403446+05:30
20	1	21	2026-12-01	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.40543+05:30	2026-12-10 20:07:37.40543+05:30
21	1	22	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.407946+05:30	2026-12-10 20:07:37.407946+05:30
22	1	24	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.409946+05:30	2026-12-10 20:07:37.409946+05:30
23	1	25	2026-12-01	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.409946+05:30	2026-12-10 20:07:37.409946+05:30
24	1	26	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.411456+05:30	2026-12-10 20:07:37.411456+05:30
25	1	27	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.41312+05:30	2026-12-10 20:07:37.41312+05:30
26	1	28	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.41412+05:30	2026-12-10 20:07:37.41412+05:30
27	1	29	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.41666+05:30	2026-12-10 20:07:37.41666+05:30
28	1	30	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.418465+05:30	2026-12-10 20:07:37.418465+05:30
29	1	31	2026-12-01	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.420476+05:30	2026-12-10 20:07:37.420476+05:30
30	1	32	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.421985+05:30	2026-12-10 20:07:37.421985+05:30
31	1	33	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.423628+05:30	2026-12-10 20:07:37.423628+05:30
32	1	34	2026-12-01	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.424624+05:30	2026-12-10 20:07:37.424624+05:30
33	1	1	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.430874+05:30	2026-12-10 20:07:37.430874+05:30
34	1	2	2026-12-02	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.432391+05:30	2026-12-10 20:07:37.432391+05:30
35	1	3	2026-12-02	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.433555+05:30	2026-12-10 20:07:37.433555+05:30
36	1	4	2026-12-02	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.435711+05:30	2026-12-10 20:07:37.435711+05:30
37	1	5	2026-12-02	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.436734+05:30	2026-12-10 20:07:37.436734+05:30
38	1	6	2026-12-02	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.438801+05:30	2026-12-10 20:07:37.438801+05:30
39	1	7	2026-12-02	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.441404+05:30	2026-12-10 20:07:37.441404+05:30
40	1	8	2026-12-02	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.444558+05:30	2026-12-10 20:07:37.444558+05:30
41	1	9	2026-12-02	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.446641+05:30	2026-12-10 20:07:37.446641+05:30
42	1	10	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.447656+05:30	2026-12-10 20:07:37.447656+05:30
43	1	11	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.450641+05:30	2026-12-10 20:07:37.450641+05:30
44	1	13	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.450641+05:30	2026-12-10 20:07:37.450641+05:30
45	1	14	2026-12-02	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.452069+05:30	2026-12-10 20:07:37.452069+05:30
46	1	15	2026-12-02	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.453579+05:30	2026-12-10 20:07:37.453579+05:30
47	1	16	2026-12-02	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.455199+05:30	2026-12-10 20:07:37.455199+05:30
48	1	17	2026-12-02	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.456216+05:30	2026-12-10 20:07:37.456216+05:30
49	1	18	2026-12-02	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.457274+05:30	2026-12-10 20:07:37.457274+05:30
50	1	19	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.459772+05:30	2026-12-10 20:07:37.459772+05:30
51	1	20	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.461886+05:30	2026-12-10 20:07:37.461886+05:30
52	1	21	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.463897+05:30	2026-12-10 20:07:37.463897+05:30
53	1	22	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.465468+05:30	2026-12-10 20:07:37.465468+05:30
54	1	24	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.465468+05:30	2026-12-10 20:07:37.465468+05:30
55	1	25	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.466974+05:30	2026-12-10 20:07:37.466974+05:30
56	1	26	2026-12-02	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.46808+05:30	2026-12-10 20:07:37.46808+05:30
57	1	27	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.470214+05:30	2026-12-10 20:07:37.470214+05:30
58	1	28	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.471257+05:30	2026-12-10 20:07:37.471257+05:30
59	1	29	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.472319+05:30	2026-12-10 20:07:37.472319+05:30
60	1	30	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.474918+05:30	2026-12-10 20:07:37.474918+05:30
61	1	31	2026-12-02	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.475951+05:30	2026-12-10 20:07:37.475951+05:30
62	1	32	2026-12-02	Working	Standard Shift	50	\N	f	2026-12-10 20:07:37.47827+05:30	2026-12-10 20:07:37.47827+05:30
63	1	33	2026-12-02	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.480383+05:30	2026-12-10 20:07:37.480383+05:30
64	1	34	2026-12-02	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.482603+05:30	2026-12-10 20:07:37.482603+05:30
65	1	1	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.488272+05:30	2026-12-10 20:07:37.488272+05:30
66	1	2	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.490281+05:30	2026-12-10 20:07:37.490281+05:30
67	1	3	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.491272+05:30	2026-12-10 20:07:37.491272+05:30
68	1	4	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.493368+05:30	2026-12-10 20:07:37.493368+05:30
69	1	5	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.498576+05:30	2026-12-10 20:07:37.498576+05:30
70	1	6	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.501958+05:30	2026-12-10 20:07:37.501958+05:30
71	1	7	2026-12-03	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.503776+05:30	2026-12-10 20:07:37.503776+05:30
72	1	8	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.505907+05:30	2026-12-10 20:07:37.505907+05:30
73	1	9	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.506934+05:30	2026-12-10 20:07:37.506934+05:30
74	1	10	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.508061+05:30	2026-12-10 20:07:37.508061+05:30
75	1	11	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.510077+05:30	2026-12-10 20:07:37.510077+05:30
76	1	13	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.511062+05:30	2026-12-10 20:07:37.511062+05:30
77	1	14	2026-12-03	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.512061+05:30	2026-12-10 20:07:37.512061+05:30
78	1	15	2026-12-03	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.514141+05:30	2026-12-10 20:07:37.514141+05:30
79	1	16	2026-12-03	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.516247+05:30	2026-12-10 20:07:37.516247+05:30
80	1	17	2026-12-03	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.518583+05:30	2026-12-10 20:07:37.518583+05:30
81	1	18	2026-12-03	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.51961+05:30	2026-12-10 20:07:37.51961+05:30
82	1	19	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.522311+05:30	2026-12-10 20:07:37.522311+05:30
83	1	20	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.523317+05:30	2026-12-10 20:07:37.523317+05:30
84	1	21	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.524311+05:30	2026-12-10 20:07:37.524311+05:30
85	1	22	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.526453+05:30	2026-12-10 20:07:37.526453+05:30
86	1	24	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.527485+05:30	2026-12-10 20:07:37.527485+05:30
87	1	25	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.528515+05:30	2026-12-10 20:07:37.528515+05:30
88	1	26	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.529511+05:30	2026-12-10 20:07:37.529511+05:30
89	1	27	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.531511+05:30	2026-12-10 20:07:37.531511+05:30
90	1	28	2026-12-03	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.533545+05:30	2026-12-10 20:07:37.533545+05:30
91	1	29	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.534807+05:30	2026-12-10 20:07:37.534807+05:30
92	1	30	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.536339+05:30	2026-12-10 20:07:37.536339+05:30
93	1	31	2026-12-03	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.537997+05:30	2026-12-10 20:07:37.537997+05:30
94	1	32	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.539095+05:30	2026-12-10 20:07:37.539095+05:30
95	1	33	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.541518+05:30	2026-12-10 20:07:37.541518+05:30
96	1	34	2026-12-03	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.542556+05:30	2026-12-10 20:07:37.542556+05:30
97	1	1	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.548132+05:30	2026-12-10 20:07:37.548132+05:30
98	1	2	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.549154+05:30	2026-12-10 20:07:37.549154+05:30
99	1	3	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.550665+05:30	2026-12-10 20:07:37.550665+05:30
100	1	4	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.552741+05:30	2026-12-10 20:07:37.552741+05:30
101	1	5	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.555453+05:30	2026-12-10 20:07:37.555453+05:30
102	1	6	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.558625+05:30	2026-12-10 20:07:37.558625+05:30
103	1	7	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.564474+05:30	2026-12-10 20:07:37.564474+05:30
104	1	8	2026-12-04	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.565471+05:30	2026-12-10 20:07:37.565471+05:30
105	1	9	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.567595+05:30	2026-12-10 20:07:37.567595+05:30
106	1	10	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.569228+05:30	2026-12-10 20:07:37.569228+05:30
107	1	11	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.572489+05:30	2026-12-10 20:07:37.572489+05:30
108	1	13	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.573628+05:30	2026-12-10 20:07:37.573628+05:30
109	1	14	2026-12-04	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.574627+05:30	2026-12-10 20:07:37.574627+05:30
110	1	15	2026-12-04	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.576089+05:30	2026-12-10 20:07:37.576089+05:30
111	1	16	2026-12-04	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.5786+05:30	2026-12-10 20:07:37.5786+05:30
112	1	17	2026-12-04	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.580385+05:30	2026-12-10 20:07:37.580385+05:30
113	1	18	2026-12-04	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.582393+05:30	2026-12-10 20:07:37.582393+05:30
114	1	19	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.5839+05:30	2026-12-10 20:07:37.5839+05:30
115	1	20	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.585909+05:30	2026-12-10 20:07:37.585909+05:30
116	1	21	2026-12-04	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.588426+05:30	2026-12-10 20:07:37.588426+05:30
117	1	22	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.590435+05:30	2026-12-10 20:07:37.590435+05:30
118	1	24	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.591129+05:30	2026-12-10 20:07:37.591129+05:30
119	1	25	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.59314+05:30	2026-12-10 20:07:37.59314+05:30
120	1	26	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.594138+05:30	2026-12-10 20:07:37.594138+05:30
121	1	27	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.596138+05:30	2026-12-10 20:07:37.596138+05:30
122	1	28	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.59914+05:30	2026-12-10 20:07:37.59914+05:30
123	1	29	2026-12-04	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.601288+05:30	2026-12-10 20:07:37.601288+05:30
124	1	30	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.602991+05:30	2026-12-10 20:07:37.602991+05:30
125	1	31	2026-12-04	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.604+05:30	2026-12-10 20:07:37.604+05:30
126	1	32	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.606+05:30	2026-12-10 20:07:37.606+05:30
127	1	33	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.607999+05:30	2026-12-10 20:07:37.607999+05:30
128	1	34	2026-12-04	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.608998+05:30	2026-12-10 20:07:37.608998+05:30
129	1	1	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.61523+05:30	2026-12-10 20:07:37.61523+05:30
130	1	2	2026-12-05	Working	Standard Shift	80	\N	f	2026-12-10 20:07:37.616229+05:30	2026-12-10 20:07:37.616229+05:30
131	1	3	2026-12-05	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.618647+05:30	2026-12-10 20:07:37.618647+05:30
132	1	4	2026-12-05	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.620658+05:30	2026-12-10 20:07:37.620658+05:30
133	1	5	2026-12-05	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.623873+05:30	2026-12-10 20:07:37.623873+05:30
134	1	6	2026-12-05	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.626874+05:30	2026-12-10 20:07:37.626874+05:30
135	1	7	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.628872+05:30	2026-12-10 20:07:37.628872+05:30
136	1	8	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.630879+05:30	2026-12-10 20:07:37.630879+05:30
137	1	9	2026-12-05	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.631877+05:30	2026-12-10 20:07:37.631877+05:30
138	1	10	2026-12-05	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.632879+05:30	2026-12-10 20:07:37.632879+05:30
139	1	11	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.634955+05:30	2026-12-10 20:07:37.634955+05:30
140	1	13	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.635957+05:30	2026-12-10 20:07:37.635957+05:30
141	1	14	2026-12-05	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.636949+05:30	2026-12-10 20:07:37.636949+05:30
142	1	15	2026-12-05	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.63795+05:30	2026-12-10 20:07:37.63795+05:30
143	1	16	2026-12-05	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.640951+05:30	2026-12-10 20:07:37.640951+05:30
144	1	17	2026-12-05	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.64417+05:30	2026-12-10 20:07:37.64417+05:30
145	1	18	2026-12-05	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.645183+05:30	2026-12-10 20:07:37.645183+05:30
146	1	19	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.647182+05:30	2026-12-10 20:07:37.647182+05:30
147	1	20	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.649184+05:30	2026-12-10 20:07:37.649184+05:30
148	1	21	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.650694+05:30	2026-12-10 20:07:37.650694+05:30
149	1	22	2026-12-05	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.652707+05:30	2026-12-10 20:07:37.652707+05:30
150	1	24	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.652707+05:30	2026-12-10 20:07:37.652707+05:30
151	1	25	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.654855+05:30	2026-12-10 20:07:37.654855+05:30
152	1	26	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.65587+05:30	2026-12-10 20:07:37.65587+05:30
153	1	27	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.658867+05:30	2026-12-10 20:07:37.658867+05:30
154	1	28	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.659866+05:30	2026-12-10 20:07:37.659866+05:30
155	1	29	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.661867+05:30	2026-12-10 20:07:37.661867+05:30
156	1	30	2026-12-05	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.663867+05:30	2026-12-10 20:07:37.663867+05:30
157	1	31	2026-12-05	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.665375+05:30	2026-12-10 20:07:37.665375+05:30
158	1	32	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.666903+05:30	2026-12-10 20:07:37.666903+05:30
159	1	33	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.668916+05:30	2026-12-10 20:07:37.668916+05:30
160	1	34	2026-12-05	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.669914+05:30	2026-12-10 20:07:37.669914+05:30
161	1	1	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.673916+05:30	2026-12-10 20:07:37.673916+05:30
162	1	2	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.675428+05:30	2026-12-10 20:07:37.675428+05:30
163	1	3	2026-12-06	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.676079+05:30	2026-12-10 20:07:37.676079+05:30
164	1	4	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.677095+05:30	2026-12-10 20:07:37.677095+05:30
165	1	5	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.679095+05:30	2026-12-10 20:07:37.679095+05:30
166	1	6	2026-12-06	Working	Standard Shift	50	\N	f	2026-12-10 20:07:37.680503+05:30	2026-12-10 20:07:37.680503+05:30
167	1	7	2026-12-06	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:37.681516+05:30	2026-12-10 20:07:37.681516+05:30
168	1	8	2026-12-06	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.682517+05:30	2026-12-10 20:07:37.682517+05:30
169	1	9	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.684027+05:30	2026-12-10 20:07:37.684027+05:30
170	1	10	2026-12-06	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:37.685041+05:30	2026-12-10 20:07:37.685041+05:30
171	1	11	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.686045+05:30	2026-12-10 20:07:37.686045+05:30
172	1	13	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.686557+05:30	2026-12-10 20:07:37.686557+05:30
173	1	14	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.687571+05:30	2026-12-10 20:07:37.687571+05:30
174	1	15	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.688569+05:30	2026-12-10 20:07:37.688569+05:30
175	1	16	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.689567+05:30	2026-12-10 20:07:37.689567+05:30
176	1	17	2026-12-06	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.691566+05:30	2026-12-10 20:07:37.691566+05:30
177	1	18	2026-12-06	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.692581+05:30	2026-12-10 20:07:37.692581+05:30
178	1	19	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.694568+05:30	2026-12-10 20:07:37.694568+05:30
179	1	20	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.695567+05:30	2026-12-10 20:07:37.695567+05:30
180	1	21	2026-12-06	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.697088+05:30	2026-12-10 20:07:37.697088+05:30
181	1	22	2026-12-06	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:37.699247+05:30	2026-12-10 20:07:37.699247+05:30
182	1	24	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.700247+05:30	2026-12-10 20:07:37.700247+05:30
183	1	25	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.700614+05:30	2026-12-10 20:07:37.700614+05:30
184	1	26	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.701621+05:30	2026-12-10 20:07:37.701621+05:30
185	1	27	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.702979+05:30	2026-12-10 20:07:37.702979+05:30
186	1	28	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.705023+05:30	2026-12-10 20:07:37.705023+05:30
187	1	29	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.706024+05:30	2026-12-10 20:07:37.706024+05:30
188	1	30	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.707631+05:30	2026-12-10 20:07:37.707631+05:30
189	1	31	2026-12-06	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.710052+05:30	2026-12-10 20:07:37.710052+05:30
190	1	32	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.71105+05:30	2026-12-10 20:07:37.71105+05:30
191	1	33	2026-12-06	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.713049+05:30	2026-12-10 20:07:37.713049+05:30
192	1	34	2026-12-06	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.714049+05:30	2026-12-10 20:07:37.714049+05:30
193	1	1	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.720154+05:30	2026-12-10 20:07:37.720154+05:30
194	1	2	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.721155+05:30	2026-12-10 20:07:37.721155+05:30
195	1	3	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.723157+05:30	2026-12-10 20:07:37.723157+05:30
196	1	4	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.724158+05:30	2026-12-10 20:07:37.724158+05:30
197	1	5	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.728375+05:30	2026-12-10 20:07:37.728375+05:30
198	1	6	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.73081+05:30	2026-12-10 20:07:37.73081+05:30
199	1	7	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.732844+05:30	2026-12-10 20:07:37.732844+05:30
200	1	8	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.733832+05:30	2026-12-10 20:07:37.733832+05:30
201	1	9	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.73532+05:30	2026-12-10 20:07:37.73532+05:30
202	1	10	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.73675+05:30	2026-12-10 20:07:37.73675+05:30
203	1	11	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.738868+05:30	2026-12-10 20:07:37.738868+05:30
204	1	13	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.739879+05:30	2026-12-10 20:07:37.739879+05:30
205	1	14	2026-12-07	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.740877+05:30	2026-12-10 20:07:37.740877+05:30
206	1	15	2026-12-07	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.742972+05:30	2026-12-10 20:07:37.742972+05:30
207	1	16	2026-12-07	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.745983+05:30	2026-12-10 20:07:37.745983+05:30
208	1	17	2026-12-07	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.747022+05:30	2026-12-10 20:07:37.747022+05:30
209	1	18	2026-12-07	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.749157+05:30	2026-12-10 20:07:37.749157+05:30
210	1	19	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.750674+05:30	2026-12-10 20:07:37.750674+05:30
211	1	20	2026-12-07	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.752296+05:30	2026-12-10 20:07:37.752296+05:30
212	1	21	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.755735+05:30	2026-12-10 20:07:37.755735+05:30
213	1	22	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.756736+05:30	2026-12-10 20:07:37.756736+05:30
214	1	24	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.756736+05:30	2026-12-10 20:07:37.756736+05:30
215	1	25	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.758521+05:30	2026-12-10 20:07:37.758521+05:30
216	1	26	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.759633+05:30	2026-12-10 20:07:37.759633+05:30
217	1	27	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.760658+05:30	2026-12-10 20:07:37.760658+05:30
218	1	28	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.762643+05:30	2026-12-10 20:07:37.762643+05:30
219	1	29	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.764645+05:30	2026-12-10 20:07:37.764645+05:30
220	1	30	2026-12-07	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.765643+05:30	2026-12-10 20:07:37.765643+05:30
221	1	31	2026-12-07	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.768607+05:30	2026-12-10 20:07:37.768607+05:30
222	1	32	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.770114+05:30	2026-12-10 20:07:37.770114+05:30
223	1	33	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.771123+05:30	2026-12-10 20:07:37.771123+05:30
224	1	34	2026-12-07	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.771123+05:30	2026-12-10 20:07:37.771123+05:30
225	1	1	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.778464+05:30	2026-12-10 20:07:37.778464+05:30
226	1	2	2026-12-08	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.778464+05:30	2026-12-10 20:07:37.778464+05:30
227	1	3	2026-12-08	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.780571+05:30	2026-12-10 20:07:37.780571+05:30
228	1	4	2026-12-08	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.783017+05:30	2026-12-10 20:07:37.783017+05:30
229	1	5	2026-12-08	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.785536+05:30	2026-12-10 20:07:37.785536+05:30
230	1	6	2026-12-08	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.787636+05:30	2026-12-10 20:07:37.787636+05:30
231	1	7	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.790252+05:30	2026-12-10 20:07:37.790252+05:30
232	1	8	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.790881+05:30	2026-12-10 20:07:37.790881+05:30
233	1	9	2026-12-08	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.791951+05:30	2026-12-10 20:07:37.791951+05:30
234	1	10	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.792955+05:30	2026-12-10 20:07:37.792955+05:30
235	1	11	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.794937+05:30	2026-12-10 20:07:37.794937+05:30
236	1	13	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.796203+05:30	2026-12-10 20:07:37.796203+05:30
237	1	14	2026-12-08	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.797203+05:30	2026-12-10 20:07:37.797203+05:30
238	1	15	2026-12-08	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.798366+05:30	2026-12-10 20:07:37.798366+05:30
239	1	16	2026-12-08	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.800862+05:30	2026-12-10 20:07:37.800862+05:30
240	1	17	2026-12-08	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.803489+05:30	2026-12-10 20:07:37.803489+05:30
241	1	18	2026-12-08	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.805864+05:30	2026-12-10 20:07:37.805864+05:30
242	1	19	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.806868+05:30	2026-12-10 20:07:37.806868+05:30
243	1	20	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.807864+05:30	2026-12-10 20:07:37.807864+05:30
244	1	21	2026-12-08	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.810683+05:30	2026-12-10 20:07:37.810683+05:30
245	1	22	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.812323+05:30	2026-12-10 20:07:37.812323+05:30
246	1	24	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.81383+05:30	2026-12-10 20:07:37.81383+05:30
247	1	25	2026-12-08	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.814867+05:30	2026-12-10 20:07:37.814867+05:30
248	1	26	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.815864+05:30	2026-12-10 20:07:37.815864+05:30
249	1	27	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.816863+05:30	2026-12-10 20:07:37.816863+05:30
250	1	28	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.818077+05:30	2026-12-10 20:07:37.818077+05:30
251	1	29	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.82011+05:30	2026-12-10 20:07:37.82011+05:30
252	1	30	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.822866+05:30	2026-12-10 20:07:37.822866+05:30
253	1	31	2026-12-08	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.823881+05:30	2026-12-10 20:07:37.823881+05:30
254	1	32	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.825866+05:30	2026-12-10 20:07:37.825866+05:30
255	1	33	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.826865+05:30	2026-12-10 20:07:37.826865+05:30
256	1	34	2026-12-08	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.828241+05:30	2026-12-10 20:07:37.828241+05:30
257	1	1	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.834918+05:30	2026-12-10 20:07:37.834918+05:30
258	1	2	2026-12-09	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.835921+05:30	2026-12-10 20:07:37.835921+05:30
259	1	3	2026-12-09	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.837036+05:30	2026-12-10 20:07:37.837036+05:30
260	1	4	2026-12-09	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.839125+05:30	2026-12-10 20:07:37.839125+05:30
261	1	5	2026-12-09	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.841122+05:30	2026-12-10 20:07:37.841122+05:30
262	1	6	2026-12-09	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.843661+05:30	2026-12-10 20:07:37.843661+05:30
263	1	7	2026-12-09	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.84566+05:30	2026-12-10 20:07:37.84566+05:30
264	1	8	2026-12-09	Working	Standard Shift	40	\N	f	2026-12-10 20:07:37.847666+05:30	2026-12-10 20:07:37.847666+05:30
265	1	9	2026-12-09	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.849666+05:30	2026-12-10 20:07:37.849666+05:30
266	1	10	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.850666+05:30	2026-12-10 20:07:37.850666+05:30
267	1	11	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.853872+05:30	2026-12-10 20:07:37.853872+05:30
268	1	13	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.854887+05:30	2026-12-10 20:07:37.854887+05:30
269	1	14	2026-12-09	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.855887+05:30	2026-12-10 20:07:37.855887+05:30
270	1	15	2026-12-09	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.856887+05:30	2026-12-10 20:07:37.856887+05:30
271	1	16	2026-12-09	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.858887+05:30	2026-12-10 20:07:37.858887+05:30
272	1	17	2026-12-09	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.859873+05:30	2026-12-10 20:07:37.859873+05:30
273	1	18	2026-12-09	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.862511+05:30	2026-12-10 20:07:37.862511+05:30
274	1	19	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.864194+05:30	2026-12-10 20:07:37.864194+05:30
275	1	20	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.866483+05:30	2026-12-10 20:07:37.866483+05:30
276	1	21	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.866992+05:30	2026-12-10 20:07:37.866992+05:30
277	1	22	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.869174+05:30	2026-12-10 20:07:37.869174+05:30
278	1	24	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.870726+05:30	2026-12-10 20:07:37.870726+05:30
279	1	25	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.870726+05:30	2026-12-10 20:07:37.870726+05:30
280	1	26	2026-12-09	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.872737+05:30	2026-12-10 20:07:37.872737+05:30
281	1	27	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.874274+05:30	2026-12-10 20:07:37.874274+05:30
282	1	28	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.875274+05:30	2026-12-10 20:07:37.875274+05:30
283	1	29	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.87726+05:30	2026-12-10 20:07:37.87726+05:30
284	1	30	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.879673+05:30	2026-12-10 20:07:37.879673+05:30
285	1	31	2026-12-09	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.880673+05:30	2026-12-10 20:07:37.880673+05:30
286	1	32	2026-12-09	Working	Standard Shift	50	\N	f	2026-12-10 20:07:37.883513+05:30	2026-12-10 20:07:37.883513+05:30
287	1	33	2026-12-09	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.884604+05:30	2026-12-10 20:07:37.884604+05:30
288	1	34	2026-12-09	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.886647+05:30	2026-12-10 20:07:37.886647+05:30
289	1	1	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.891651+05:30	2026-12-10 20:07:37.891651+05:30
290	1	2	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.893822+05:30	2026-12-10 20:07:37.893822+05:30
291	1	3	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.894851+05:30	2026-12-10 20:07:37.894851+05:30
292	1	4	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.896841+05:30	2026-12-10 20:07:37.896841+05:30
293	1	5	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.900993+05:30	2026-12-10 20:07:37.900993+05:30
294	1	6	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.903768+05:30	2026-12-10 20:07:37.903768+05:30
295	1	7	2026-12-10	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.905365+05:30	2026-12-10 20:07:37.905365+05:30
296	1	8	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.907391+05:30	2026-12-10 20:07:37.907391+05:30
297	1	9	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.908379+05:30	2026-12-10 20:07:37.908379+05:30
298	1	10	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.909441+05:30	2026-12-10 20:07:37.909441+05:30
299	1	11	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.911429+05:30	2026-12-10 20:07:37.911429+05:30
300	1	13	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.912426+05:30	2026-12-10 20:07:37.912426+05:30
301	1	14	2026-12-10	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.914243+05:30	2026-12-10 20:07:37.914243+05:30
302	1	15	2026-12-10	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.914751+05:30	2026-12-10 20:07:37.914751+05:30
303	1	16	2026-12-10	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.917271+05:30	2026-12-10 20:07:37.917271+05:30
304	1	17	2026-12-10	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.920121+05:30	2026-12-10 20:07:37.920121+05:30
305	1	18	2026-12-10	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.921533+05:30	2026-12-10 20:07:37.921533+05:30
306	1	19	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.922533+05:30	2026-12-10 20:07:37.922533+05:30
307	1	20	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.923745+05:30	2026-12-10 20:07:37.923745+05:30
308	1	21	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.925253+05:30	2026-12-10 20:07:37.925253+05:30
309	1	22	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.927379+05:30	2026-12-10 20:07:37.927379+05:30
310	1	24	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.928364+05:30	2026-12-10 20:07:37.928364+05:30
311	1	25	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.929365+05:30	2026-12-10 20:07:37.929365+05:30
312	1	26	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.930613+05:30	2026-12-10 20:07:37.930613+05:30
313	1	27	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.932781+05:30	2026-12-10 20:07:37.932781+05:30
314	1	28	2026-12-10	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.933803+05:30	2026-12-10 20:07:37.933803+05:30
315	1	29	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.936014+05:30	2026-12-10 20:07:37.936014+05:30
316	1	30	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.93704+05:30	2026-12-10 20:07:37.93704+05:30
317	1	31	2026-12-10	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.93805+05:30	2026-12-10 20:07:37.93805+05:30
318	1	32	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.940223+05:30	2026-12-10 20:07:37.940223+05:30
319	1	33	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.941287+05:30	2026-12-10 20:07:37.941287+05:30
320	1	34	2026-12-10	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.942339+05:30	2026-12-10 20:07:37.942339+05:30
321	1	1	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.949314+05:30	2026-12-10 20:07:37.949314+05:30
322	1	2	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.95084+05:30	2026-12-10 20:07:37.95084+05:30
323	1	3	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.951849+05:30	2026-12-10 20:07:37.951849+05:30
324	1	4	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.954216+05:30	2026-12-10 20:07:37.954216+05:30
325	1	5	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.956603+05:30	2026-12-10 20:07:37.956603+05:30
326	1	6	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.959161+05:30	2026-12-10 20:07:37.959161+05:30
327	1	7	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.961251+05:30	2026-12-10 20:07:37.961251+05:30
328	1	8	2026-12-11	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.963315+05:30	2026-12-10 20:07:37.963315+05:30
329	1	9	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.964617+05:30	2026-12-10 20:07:37.964617+05:30
330	1	10	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.965619+05:30	2026-12-10 20:07:37.965619+05:30
331	1	11	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.967665+05:30	2026-12-10 20:07:37.967665+05:30
332	1	13	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.968966+05:30	2026-12-10 20:07:37.968966+05:30
333	1	14	2026-12-11	Working	Standard Shift	100	\N	f	2026-12-10 20:07:37.971065+05:30	2026-12-10 20:07:37.971065+05:30
334	1	15	2026-12-11	Working	Standard Shift	90	\N	f	2026-12-10 20:07:37.972083+05:30	2026-12-10 20:07:37.972083+05:30
335	1	16	2026-12-11	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.97407+05:30	2026-12-10 20:07:37.97407+05:30
336	1	17	2026-12-11	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.977079+05:30	2026-12-10 20:07:37.977079+05:30
337	1	18	2026-12-11	Working	Standard Shift	70	\N	f	2026-12-10 20:07:37.97862+05:30	2026-12-10 20:07:37.97862+05:30
338	1	19	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.980652+05:30	2026-12-10 20:07:37.980652+05:30
339	1	20	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.982156+05:30	2026-12-10 20:07:37.982156+05:30
340	1	21	2026-12-11	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.983674+05:30	2026-12-10 20:07:37.983674+05:30
341	1	22	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.985738+05:30	2026-12-10 20:07:37.985738+05:30
342	1	24	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.986769+05:30	2026-12-10 20:07:37.986769+05:30
343	1	25	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.987336+05:30	2026-12-10 20:07:37.987336+05:30
344	1	26	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.987929+05:30	2026-12-10 20:07:37.987929+05:30
345	1	27	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.990197+05:30	2026-12-10 20:07:37.990197+05:30
346	1	28	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.991452+05:30	2026-12-10 20:07:37.991452+05:30
347	1	29	2026-12-11	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:37.993675+05:30	2026-12-10 20:07:37.993675+05:30
348	1	30	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.994679+05:30	2026-12-10 20:07:37.994679+05:30
349	1	31	2026-12-11	Working	Standard Shift	60	\N	f	2026-12-10 20:07:37.99612+05:30	2026-12-10 20:07:37.99612+05:30
350	1	32	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.998239+05:30	2026-12-10 20:07:37.998239+05:30
351	1	33	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:37.999283+05:30	2026-12-10 20:07:37.999283+05:30
352	1	34	2026-12-11	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.001038+05:30	2026-12-10 20:07:38.001038+05:30
353	1	1	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.006685+05:30	2026-12-10 20:07:38.006685+05:30
354	1	2	2026-12-12	Working	Standard Shift	80	\N	f	2026-12-10 20:07:38.008813+05:30	2026-12-10 20:07:38.008813+05:30
355	1	3	2026-12-12	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.010089+05:30	2026-12-10 20:07:38.010089+05:30
356	1	4	2026-12-12	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.012556+05:30	2026-12-10 20:07:38.012556+05:30
357	1	5	2026-12-12	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.015032+05:30	2026-12-10 20:07:38.015032+05:30
358	1	6	2026-12-12	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.01754+05:30	2026-12-10 20:07:38.01754+05:30
359	1	7	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.020259+05:30	2026-12-10 20:07:38.020259+05:30
360	1	8	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.022634+05:30	2026-12-10 20:07:38.022634+05:30
361	1	9	2026-12-12	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.023637+05:30	2026-12-10 20:07:38.023637+05:30
362	1	10	2026-12-12	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.024953+05:30	2026-12-10 20:07:38.024953+05:30
363	1	11	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.026976+05:30	2026-12-10 20:07:38.026976+05:30
364	1	13	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.028867+05:30	2026-12-10 20:07:38.028867+05:30
365	1	14	2026-12-12	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.029481+05:30	2026-12-10 20:07:38.029481+05:30
366	1	15	2026-12-12	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.030514+05:30	2026-12-10 20:07:38.030514+05:30
367	1	16	2026-12-12	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.033591+05:30	2026-12-10 20:07:38.033591+05:30
368	1	17	2026-12-12	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.035319+05:30	2026-12-10 20:07:38.035319+05:30
369	1	18	2026-12-12	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.037344+05:30	2026-12-10 20:07:38.037344+05:30
370	1	19	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.039456+05:30	2026-12-10 20:07:38.039456+05:30
371	1	20	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.041087+05:30	2026-12-10 20:07:38.041087+05:30
372	1	21	2026-12-12	Working	Standard Shift	30	\N	f	2026-12-10 20:07:38.044072+05:30	2026-12-10 20:07:38.044072+05:30
373	1	22	2026-12-12	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.046438+05:30	2026-12-10 20:07:38.046438+05:30
374	1	24	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.047475+05:30	2026-12-10 20:07:38.047475+05:30
375	1	25	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.048471+05:30	2026-12-10 20:07:38.048471+05:30
376	1	26	2026-12-12	Comp-Off	Standard Shift	0	Approved Comp-Off: Compensatory off for Black Friday weekend coverage	f	2026-12-10 20:07:38.04999+05:30	2026-12-10 20:07:38.04999+05:30
377	1	27	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.051139+05:30	2026-12-10 20:07:38.051139+05:30
378	1	28	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.052171+05:30	2026-12-10 20:07:38.052171+05:30
379	1	29	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.054433+05:30	2026-12-10 20:07:38.054433+05:30
380	1	30	2026-12-12	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.055449+05:30	2026-12-10 20:07:38.055449+05:30
381	1	31	2026-12-12	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.057599+05:30	2026-12-10 20:07:38.057599+05:30
382	1	32	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.058599+05:30	2026-12-10 20:07:38.058599+05:30
383	1	33	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.060599+05:30	2026-12-10 20:07:38.060599+05:30
384	1	34	2026-12-12	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.061105+05:30	2026-12-10 20:07:38.061105+05:30
385	1	1	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.065166+05:30	2026-12-10 20:07:38.065166+05:30
386	1	2	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.066175+05:30	2026-12-10 20:07:38.066175+05:30
387	1	3	2026-12-13	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.067148+05:30	2026-12-10 20:07:38.067148+05:30
388	1	4	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.068311+05:30	2026-12-10 20:07:38.068311+05:30
389	1	5	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.069902+05:30	2026-12-10 20:07:38.069902+05:30
390	1	6	2026-12-13	Working	Standard Shift	50	\N	f	2026-12-10 20:07:38.070897+05:30	2026-12-10 20:07:38.070897+05:30
391	1	7	2026-12-13	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.071545+05:30	2026-12-10 20:07:38.071545+05:30
392	1	8	2026-12-13	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.073592+05:30	2026-12-10 20:07:38.073592+05:30
393	1	9	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.074595+05:30	2026-12-10 20:07:38.074595+05:30
394	1	10	2026-12-13	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.075598+05:30	2026-12-10 20:07:38.075598+05:30
395	1	11	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.076605+05:30	2026-12-10 20:07:38.076605+05:30
396	1	13	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.077609+05:30	2026-12-10 20:07:38.077609+05:30
397	1	14	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.078716+05:30	2026-12-10 20:07:38.078716+05:30
398	1	15	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.079778+05:30	2026-12-10 20:07:38.079778+05:30
399	1	16	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.079778+05:30	2026-12-10 20:07:38.079778+05:30
400	1	17	2026-12-13	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.081887+05:30	2026-12-10 20:07:38.081887+05:30
401	1	18	2026-12-13	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.082899+05:30	2026-12-10 20:07:38.082899+05:30
402	1	19	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.084418+05:30	2026-12-10 20:07:38.084418+05:30
403	1	20	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.085637+05:30	2026-12-10 20:07:38.085637+05:30
404	1	21	2026-12-13	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.088072+05:30	2026-12-10 20:07:38.088072+05:30
405	1	22	2026-12-13	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.089226+05:30	2026-12-10 20:07:38.089226+05:30
406	1	24	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.090226+05:30	2026-12-10 20:07:38.090226+05:30
407	1	25	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.090226+05:30	2026-12-10 20:07:38.090226+05:30
408	1	26	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.092335+05:30	2026-12-10 20:07:38.092335+05:30
409	1	27	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.094346+05:30	2026-12-10 20:07:38.094346+05:30
410	1	28	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.09638+05:30	2026-12-10 20:07:38.09638+05:30
411	1	29	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.097394+05:30	2026-12-10 20:07:38.097394+05:30
412	1	30	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.099379+05:30	2026-12-10 20:07:38.099379+05:30
413	1	31	2026-12-13	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.101956+05:30	2026-12-10 20:07:38.101956+05:30
414	1	32	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.103568+05:30	2026-12-10 20:07:38.103568+05:30
415	1	33	2026-12-13	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.104578+05:30	2026-12-10 20:07:38.104578+05:30
416	1	34	2026-12-13	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.105563+05:30	2026-12-10 20:07:38.105563+05:30
417	1	1	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.112521+05:30	2026-12-10 20:07:38.112521+05:30
418	1	2	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.11303+05:30	2026-12-10 20:07:38.11303+05:30
419	1	3	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.114133+05:30	2026-12-10 20:07:38.114133+05:30
420	1	4	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.116899+05:30	2026-12-10 20:07:38.116899+05:30
421	1	5	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.119181+05:30	2026-12-10 20:07:38.119181+05:30
422	1	6	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.121278+05:30	2026-12-10 20:07:38.121278+05:30
423	1	7	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.123416+05:30	2026-12-10 20:07:38.123416+05:30
424	1	8	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.12604+05:30	2026-12-10 20:07:38.12604+05:30
425	1	9	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.127043+05:30	2026-12-10 20:07:38.127043+05:30
426	1	10	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.128039+05:30	2026-12-10 20:07:38.128039+05:30
427	1	11	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.130089+05:30	2026-12-10 20:07:38.130089+05:30
428	1	13	2026-12-14	Working	Standard Shift	30	\N	f	2026-12-10 20:07:38.131243+05:30	2026-12-10 20:07:38.131243+05:30
429	1	14	2026-12-14	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.132248+05:30	2026-12-10 20:07:38.132248+05:30
430	1	15	2026-12-14	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.134301+05:30	2026-12-10 20:07:38.134301+05:30
431	1	16	2026-12-14	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.136413+05:30	2026-12-10 20:07:38.136413+05:30
432	1	17	2026-12-14	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.138807+05:30	2026-12-10 20:07:38.138807+05:30
433	1	18	2026-12-14	Leave	Standard Shift	0	Approved Planned Leave: Family function	f	2026-12-10 20:07:38.140839+05:30	2026-12-10 20:07:38.140839+05:30
434	1	19	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.141871+05:30	2026-12-10 20:07:38.141871+05:30
435	1	20	2026-12-14	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.142871+05:30	2026-12-10 20:07:38.142871+05:30
436	1	21	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.14459+05:30	2026-12-10 20:07:38.14459+05:30
437	1	22	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.145842+05:30	2026-12-10 20:07:38.145842+05:30
438	1	24	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.146841+05:30	2026-12-10 20:07:38.146841+05:30
439	1	25	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.147956+05:30	2026-12-10 20:07:38.147956+05:30
440	1	26	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.148943+05:30	2026-12-10 20:07:38.148943+05:30
441	1	27	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.150379+05:30	2026-12-10 20:07:38.150379+05:30
442	1	28	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.152412+05:30	2026-12-10 20:07:38.152412+05:30
443	1	29	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.154898+05:30	2026-12-10 20:07:38.154898+05:30
444	1	30	2026-12-14	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.155925+05:30	2026-12-10 20:07:38.155925+05:30
445	1	31	2026-12-14	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.158261+05:30	2026-12-10 20:07:38.158261+05:30
446	1	32	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.16041+05:30	2026-12-10 20:07:38.16041+05:30
447	1	33	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.16041+05:30	2026-12-10 20:07:38.16041+05:30
448	1	34	2026-12-14	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.161879+05:30	2026-12-10 20:07:38.161879+05:30
449	1	1	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.168913+05:30	2026-12-10 20:07:38.168913+05:30
450	1	2	2026-12-15	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.169915+05:30	2026-12-10 20:07:38.169915+05:30
451	1	3	2026-12-15	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.170915+05:30	2026-12-10 20:07:38.170915+05:30
452	1	4	2026-12-15	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.173916+05:30	2026-12-10 20:07:38.173916+05:30
453	1	5	2026-12-15	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.176043+05:30	2026-12-10 20:07:38.176043+05:30
454	1	6	2026-12-15	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.17807+05:30	2026-12-10 20:07:38.17807+05:30
455	1	7	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.180055+05:30	2026-12-10 20:07:38.180055+05:30
456	1	8	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.1811+05:30	2026-12-10 20:07:38.1811+05:30
457	1	9	2026-12-15	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.182098+05:30	2026-12-10 20:07:38.182098+05:30
458	1	10	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.183607+05:30	2026-12-10 20:07:38.183607+05:30
459	1	11	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.186238+05:30	2026-12-10 20:07:38.186238+05:30
460	1	13	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.186238+05:30	2026-12-10 20:07:38.186238+05:30
461	1	14	2026-12-15	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.187701+05:30	2026-12-10 20:07:38.187701+05:30
462	1	15	2026-12-15	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.189684+05:30	2026-12-10 20:07:38.189684+05:30
463	1	16	2026-12-15	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.191748+05:30	2026-12-10 20:07:38.191748+05:30
464	1	17	2026-12-15	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.194007+05:30	2026-12-10 20:07:38.194007+05:30
465	1	18	2026-12-15	Leave	Standard Shift	0	Approved Planned Leave: Family function	f	2026-12-10 20:07:38.195022+05:30	2026-12-10 20:07:38.195022+05:30
466	1	19	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.196516+05:30	2026-12-10 20:07:38.196516+05:30
467	1	20	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.196516+05:30	2026-12-10 20:07:38.196516+05:30
468	1	21	2026-12-15	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.198894+05:30	2026-12-10 20:07:38.198894+05:30
535	1	25	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.315894+05:30	2026-12-10 20:07:38.315894+05:30
469	1	22	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.200985+05:30	2026-12-10 20:07:38.200985+05:30
470	1	24	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.202341+05:30	2026-12-10 20:07:38.202341+05:30
471	1	25	2026-12-15	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.203384+05:30	2026-12-10 20:07:38.203384+05:30
472	1	26	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.204675+05:30	2026-12-10 20:07:38.204675+05:30
473	1	27	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.204675+05:30	2026-12-10 20:07:38.204675+05:30
474	1	28	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.206793+05:30	2026-12-10 20:07:38.206793+05:30
475	1	29	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.208959+05:30	2026-12-10 20:07:38.208959+05:30
476	1	30	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.21109+05:30	2026-12-10 20:07:38.21109+05:30
477	1	31	2026-12-15	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.212205+05:30	2026-12-10 20:07:38.212205+05:30
478	1	32	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.214594+05:30	2026-12-10 20:07:38.214594+05:30
479	1	33	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.215631+05:30	2026-12-10 20:07:38.215631+05:30
480	1	34	2026-12-15	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.217125+05:30	2026-12-10 20:07:38.217125+05:30
481	1	1	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.224294+05:30	2026-12-10 20:07:38.224294+05:30
482	1	2	2026-12-16	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.225296+05:30	2026-12-10 20:07:38.225296+05:30
483	1	3	2026-12-16	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.225296+05:30	2026-12-10 20:07:38.225296+05:30
484	1	4	2026-12-16	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.228892+05:30	2026-12-10 20:07:38.228892+05:30
485	1	5	2026-12-16	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.229892+05:30	2026-12-10 20:07:38.229892+05:30
486	1	6	2026-12-16	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.231318+05:30	2026-12-10 20:07:38.231318+05:30
487	1	7	2026-12-16	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.233886+05:30	2026-12-10 20:07:38.233886+05:30
488	1	8	2026-12-16	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.235896+05:30	2026-12-10 20:07:38.235896+05:30
489	1	9	2026-12-16	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.238051+05:30	2026-12-10 20:07:38.238051+05:30
490	1	10	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.24006+05:30	2026-12-10 20:07:38.24006+05:30
491	1	11	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.242061+05:30	2026-12-10 20:07:38.242061+05:30
492	1	13	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.243062+05:30	2026-12-10 20:07:38.243062+05:30
493	1	14	2026-12-16	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.244061+05:30	2026-12-10 20:07:38.244061+05:30
494	1	15	2026-12-16	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.245062+05:30	2026-12-10 20:07:38.245062+05:30
495	1	16	2026-12-16	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.248061+05:30	2026-12-10 20:07:38.248061+05:30
496	1	17	2026-12-16	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.24857+05:30	2026-12-10 20:07:38.24857+05:30
497	1	18	2026-12-16	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.250581+05:30	2026-12-10 20:07:38.250581+05:30
498	1	19	2026-12-16	Unavailable	Standard Shift	0	Mandatory compliance training workshop	f	2026-12-10 20:07:38.252097+05:30	2026-12-10 20:07:38.252097+05:30
499	1	20	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.254468+05:30	2026-12-10 20:07:38.254468+05:30
500	1	21	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.25503+05:30	2026-12-10 20:07:38.25503+05:30
501	1	22	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.256054+05:30	2026-12-10 20:07:38.256054+05:30
502	1	24	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.257548+05:30	2026-12-10 20:07:38.257548+05:30
503	1	25	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.258548+05:30	2026-12-10 20:07:38.258548+05:30
504	1	26	2026-12-16	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.259057+05:30	2026-12-10 20:07:38.259057+05:30
505	1	27	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.2612+05:30	2026-12-10 20:07:38.2612+05:30
506	1	28	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.2612+05:30	2026-12-10 20:07:38.2612+05:30
507	1	29	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.262598+05:30	2026-12-10 20:07:38.262598+05:30
508	1	30	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.265477+05:30	2026-12-10 20:07:38.265477+05:30
509	1	31	2026-12-16	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.266999+05:30	2026-12-10 20:07:38.266999+05:30
510	1	32	2026-12-16	Working	Standard Shift	50	\N	f	2026-12-10 20:07:38.269057+05:30	2026-12-10 20:07:38.269057+05:30
511	1	33	2026-12-16	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.269565+05:30	2026-12-10 20:07:38.269565+05:30
512	1	34	2026-12-16	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.271826+05:30	2026-12-10 20:07:38.271826+05:30
513	1	1	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.278044+05:30	2026-12-10 20:07:38.278044+05:30
514	1	2	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.279559+05:30	2026-12-10 20:07:38.279559+05:30
515	1	3	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.280236+05:30	2026-12-10 20:07:38.280236+05:30
516	1	4	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.28361+05:30	2026-12-10 20:07:38.28361+05:30
517	1	5	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.286969+05:30	2026-12-10 20:07:38.286969+05:30
518	1	6	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.289013+05:30	2026-12-10 20:07:38.289013+05:30
519	1	7	2026-12-17	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.291553+05:30	2026-12-10 20:07:38.291553+05:30
520	1	8	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.293635+05:30	2026-12-10 20:07:38.293635+05:30
521	1	9	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.29463+05:30	2026-12-10 20:07:38.29463+05:30
522	1	10	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.295739+05:30	2026-12-10 20:07:38.295739+05:30
523	1	11	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.297894+05:30	2026-12-10 20:07:38.297894+05:30
524	1	13	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.29889+05:30	2026-12-10 20:07:38.29889+05:30
525	1	14	2026-12-17	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.300418+05:30	2026-12-10 20:07:38.300418+05:30
526	1	15	2026-12-17	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.301555+05:30	2026-12-10 20:07:38.301555+05:30
527	1	16	2026-12-17	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.30332+05:30	2026-12-10 20:07:38.30332+05:30
528	1	17	2026-12-17	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.30599+05:30	2026-12-10 20:07:38.30599+05:30
529	1	18	2026-12-17	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.308022+05:30	2026-12-10 20:07:38.308022+05:30
530	1	19	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.309042+05:30	2026-12-10 20:07:38.309042+05:30
531	1	20	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.310754+05:30	2026-12-10 20:07:38.310754+05:30
532	1	21	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.312473+05:30	2026-12-10 20:07:38.312473+05:30
533	1	22	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.31447+05:30	2026-12-10 20:07:38.31447+05:30
534	1	24	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.31447+05:30	2026-12-10 20:07:38.31447+05:30
536	1	26	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.317404+05:30	2026-12-10 20:07:38.317404+05:30
537	1	27	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.319082+05:30	2026-12-10 20:07:38.319082+05:30
538	1	28	2026-12-17	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.321066+05:30	2026-12-10 20:07:38.321066+05:30
539	1	29	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.321573+05:30	2026-12-10 20:07:38.321573+05:30
540	1	30	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.323922+05:30	2026-12-10 20:07:38.323922+05:30
541	1	31	2026-12-17	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.325175+05:30	2026-12-10 20:07:38.325175+05:30
542	1	32	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.327176+05:30	2026-12-10 20:07:38.327176+05:30
543	1	33	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.328554+05:30	2026-12-10 20:07:38.328554+05:30
544	1	34	2026-12-17	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.329554+05:30	2026-12-10 20:07:38.329554+05:30
545	1	1	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.338616+05:30	2026-12-10 20:07:38.338616+05:30
546	1	2	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.33962+05:30	2026-12-10 20:07:38.33962+05:30
547	1	3	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.340617+05:30	2026-12-10 20:07:38.340617+05:30
548	1	4	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.343756+05:30	2026-12-10 20:07:38.343756+05:30
549	1	5	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.346256+05:30	2026-12-10 20:07:38.346256+05:30
550	1	6	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.348751+05:30	2026-12-10 20:07:38.348751+05:30
551	1	7	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.350275+05:30	2026-12-10 20:07:38.350275+05:30
552	1	8	2026-12-18	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.353007+05:30	2026-12-10 20:07:38.353007+05:30
553	1	9	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.354018+05:30	2026-12-10 20:07:38.354018+05:30
554	1	10	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.355312+05:30	2026-12-10 20:07:38.355312+05:30
555	1	11	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.357393+05:30	2026-12-10 20:07:38.357393+05:30
556	1	13	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.358393+05:30	2026-12-10 20:07:38.358393+05:30
557	1	14	2026-12-18	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.358393+05:30	2026-12-10 20:07:38.358393+05:30
558	1	15	2026-12-18	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.360618+05:30	2026-12-10 20:07:38.360618+05:30
559	1	16	2026-12-18	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.36327+05:30	2026-12-10 20:07:38.36327+05:30
560	1	17	2026-12-18	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.365596+05:30	2026-12-10 20:07:38.365596+05:30
561	1	18	2026-12-18	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.367106+05:30	2026-12-10 20:07:38.367106+05:30
562	1	19	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.368126+05:30	2026-12-10 20:07:38.368126+05:30
563	1	20	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.370524+05:30	2026-12-10 20:07:38.370524+05:30
564	1	21	2026-12-18	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.371518+05:30	2026-12-10 20:07:38.371518+05:30
565	1	22	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.373669+05:30	2026-12-10 20:07:38.373669+05:30
566	1	24	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.374689+05:30	2026-12-10 20:07:38.374689+05:30
567	1	25	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.375978+05:30	2026-12-10 20:07:38.375978+05:30
568	1	26	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.37699+05:30	2026-12-10 20:07:38.37699+05:30
569	1	27	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.379156+05:30	2026-12-10 20:07:38.379156+05:30
570	1	28	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.380157+05:30	2026-12-10 20:07:38.380157+05:30
571	1	29	2026-12-18	Leave	Standard Shift	0	Approved Sick Leave: Medical appointment	f	2026-12-10 20:07:38.382655+05:30	2026-12-10 20:07:38.382655+05:30
572	1	30	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.384162+05:30	2026-12-10 20:07:38.384162+05:30
573	1	31	2026-12-18	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.385172+05:30	2026-12-10 20:07:38.385172+05:30
574	1	32	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.387173+05:30	2026-12-10 20:07:38.387173+05:30
575	1	33	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.388188+05:30	2026-12-10 20:07:38.388188+05:30
576	1	34	2026-12-18	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.389503+05:30	2026-12-10 20:07:38.389503+05:30
577	1	1	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.395773+05:30	2026-12-10 20:07:38.395773+05:30
578	1	2	2026-12-19	Working	Standard Shift	80	\N	f	2026-12-10 20:07:38.397189+05:30	2026-12-10 20:07:38.397189+05:30
579	1	3	2026-12-19	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.398185+05:30	2026-12-10 20:07:38.398185+05:30
580	1	4	2026-12-19	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.400692+05:30	2026-12-10 20:07:38.400692+05:30
581	1	5	2026-12-19	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.403421+05:30	2026-12-10 20:07:38.403421+05:30
582	1	6	2026-12-19	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.40494+05:30	2026-12-10 20:07:38.40494+05:30
583	1	7	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.407442+05:30	2026-12-10 20:07:38.407442+05:30
584	1	8	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.409487+05:30	2026-12-10 20:07:38.409487+05:30
585	1	9	2026-12-19	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.410832+05:30	2026-12-10 20:07:38.410832+05:30
586	1	10	2026-12-19	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.411833+05:30	2026-12-10 20:07:38.411833+05:30
587	1	11	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.413896+05:30	2026-12-10 20:07:38.413896+05:30
588	1	13	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.415417+05:30	2026-12-10 20:07:38.415417+05:30
589	1	14	2026-12-19	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.415417+05:30	2026-12-10 20:07:38.415417+05:30
590	1	15	2026-12-19	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.41754+05:30	2026-12-10 20:07:38.41754+05:30
591	1	16	2026-12-19	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.41945+05:30	2026-12-10 20:07:38.41945+05:30
592	1	17	2026-12-19	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.421601+05:30	2026-12-10 20:07:38.421601+05:30
593	1	18	2026-12-19	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.423723+05:30	2026-12-10 20:07:38.423723+05:30
594	1	19	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.425493+05:30	2026-12-10 20:07:38.425493+05:30
595	1	20	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.42712+05:30	2026-12-10 20:07:38.42712+05:30
596	1	21	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.429124+05:30	2026-12-10 20:07:38.429124+05:30
597	1	22	2026-12-19	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.430104+05:30	2026-12-10 20:07:38.430104+05:30
598	1	24	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.43137+05:30	2026-12-10 20:07:38.43137+05:30
599	1	25	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.432367+05:30	2026-12-10 20:07:38.432367+05:30
600	1	26	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.433737+05:30	2026-12-10 20:07:38.433737+05:30
601	1	27	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.434833+05:30	2026-12-10 20:07:38.434833+05:30
602	1	28	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.437379+05:30	2026-12-10 20:07:38.437379+05:30
603	1	29	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.438396+05:30	2026-12-10 20:07:38.438396+05:30
604	1	30	2026-12-19	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.440587+05:30	2026-12-10 20:07:38.440587+05:30
605	1	31	2026-12-19	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.441672+05:30	2026-12-10 20:07:38.441672+05:30
606	1	32	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.44314+05:30	2026-12-10 20:07:38.44314+05:30
607	1	33	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.445274+05:30	2026-12-10 20:07:38.445274+05:30
608	1	34	2026-12-19	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.446309+05:30	2026-12-10 20:07:38.446309+05:30
609	1	1	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.448932+05:30	2026-12-10 20:07:38.448932+05:30
610	1	2	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.450441+05:30	2026-12-10 20:07:38.450441+05:30
611	1	3	2026-12-20	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.451629+05:30	2026-12-10 20:07:38.451629+05:30
612	1	4	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.452608+05:30	2026-12-10 20:07:38.452608+05:30
613	1	5	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.454916+05:30	2026-12-10 20:07:38.454916+05:30
614	1	6	2026-12-20	Working	Standard Shift	50	\N	f	2026-12-10 20:07:38.455916+05:30	2026-12-10 20:07:38.455916+05:30
615	1	7	2026-12-20	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.45692+05:30	2026-12-10 20:07:38.45692+05:30
616	1	8	2026-12-20	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.458509+05:30	2026-12-10 20:07:38.458509+05:30
617	1	9	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.459509+05:30	2026-12-10 20:07:38.459509+05:30
618	1	10	2026-12-20	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.460513+05:30	2026-12-10 20:07:38.460513+05:30
619	1	11	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.461509+05:30	2026-12-10 20:07:38.461509+05:30
620	1	13	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.462513+05:30	2026-12-10 20:07:38.462513+05:30
621	1	14	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.463509+05:30	2026-12-10 20:07:38.463509+05:30
622	1	15	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.464513+05:30	2026-12-10 20:07:38.464513+05:30
623	1	16	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.465509+05:30	2026-12-10 20:07:38.465509+05:30
624	1	17	2026-12-20	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.467031+05:30	2026-12-10 20:07:38.467031+05:30
625	1	18	2026-12-20	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.467619+05:30	2026-12-10 20:07:38.467619+05:30
626	1	19	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.469963+05:30	2026-12-10 20:07:38.469963+05:30
627	1	20	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.470964+05:30	2026-12-10 20:07:38.470964+05:30
628	1	21	2026-12-20	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.472174+05:30	2026-12-10 20:07:38.472174+05:30
629	1	22	2026-12-20	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.474241+05:30	2026-12-10 20:07:38.474241+05:30
630	1	24	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.47524+05:30	2026-12-10 20:07:38.47524+05:30
631	1	25	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.47524+05:30	2026-12-10 20:07:38.47524+05:30
632	1	26	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.476492+05:30	2026-12-10 20:07:38.476492+05:30
633	1	27	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.478002+05:30	2026-12-10 20:07:38.478002+05:30
634	1	28	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.48009+05:30	2026-12-10 20:07:38.48009+05:30
635	1	29	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.48109+05:30	2026-12-10 20:07:38.48109+05:30
636	1	30	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.48309+05:30	2026-12-10 20:07:38.48309+05:30
637	1	31	2026-12-20	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.484869+05:30	2026-12-10 20:07:38.484869+05:30
638	1	32	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.485933+05:30	2026-12-10 20:07:38.485933+05:30
639	1	33	2026-12-20	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.489004+05:30	2026-12-10 20:07:38.489004+05:30
640	1	34	2026-12-20	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.490017+05:30	2026-12-10 20:07:38.490017+05:30
641	1	1	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.495548+05:30	2026-12-10 20:07:38.495548+05:30
642	1	2	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.497567+05:30	2026-12-10 20:07:38.497567+05:30
643	1	3	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.499193+05:30	2026-12-10 20:07:38.499193+05:30
644	1	4	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.500232+05:30	2026-12-10 20:07:38.500232+05:30
645	1	5	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.503658+05:30	2026-12-10 20:07:38.503658+05:30
646	1	6	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.506669+05:30	2026-12-10 20:07:38.506669+05:30
647	1	7	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.509178+05:30	2026-12-10 20:07:38.509178+05:30
648	1	8	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.510811+05:30	2026-12-10 20:07:38.510811+05:30
649	1	9	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.511797+05:30	2026-12-10 20:07:38.511797+05:30
650	1	10	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.512797+05:30	2026-12-10 20:07:38.512797+05:30
651	1	11	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.514812+05:30	2026-12-10 20:07:38.514812+05:30
652	1	13	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.515796+05:30	2026-12-10 20:07:38.515796+05:30
653	1	14	2026-12-21	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.517305+05:30	2026-12-10 20:07:38.517305+05:30
654	1	15	2026-12-21	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.518401+05:30	2026-12-10 20:07:38.518401+05:30
655	1	16	2026-12-21	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.521161+05:30	2026-12-10 20:07:38.521161+05:30
656	1	17	2026-12-21	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.523162+05:30	2026-12-10 20:07:38.523162+05:30
657	1	18	2026-12-21	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.524162+05:30	2026-12-10 20:07:38.524162+05:30
658	1	19	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.526304+05:30	2026-12-10 20:07:38.526304+05:30
659	1	20	2026-12-21	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.528304+05:30	2026-12-10 20:07:38.528304+05:30
660	1	21	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.53043+05:30	2026-12-10 20:07:38.53043+05:30
661	1	22	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.53043+05:30	2026-12-10 20:07:38.53043+05:30
662	1	24	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.53144+05:30	2026-12-10 20:07:38.53144+05:30
663	1	25	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.532578+05:30	2026-12-10 20:07:38.532578+05:30
664	1	26	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.534083+05:30	2026-12-10 20:07:38.534083+05:30
665	1	27	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.535095+05:30	2026-12-10 20:07:38.535095+05:30
666	1	28	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.537458+05:30	2026-12-10 20:07:38.537458+05:30
667	1	29	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.538458+05:30	2026-12-10 20:07:38.538458+05:30
668	1	30	2026-12-21	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.540896+05:30	2026-12-10 20:07:38.540896+05:30
669	1	31	2026-12-21	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.541909+05:30	2026-12-10 20:07:38.541909+05:30
670	1	32	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.543907+05:30	2026-12-10 20:07:38.543907+05:30
671	1	33	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.544907+05:30	2026-12-10 20:07:38.544907+05:30
672	1	34	2026-12-21	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.544907+05:30	2026-12-10 20:07:38.544907+05:30
673	1	1	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.55133+05:30	2026-12-10 20:07:38.55133+05:30
674	1	2	2026-12-22	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.552339+05:30	2026-12-10 20:07:38.552339+05:30
675	1	3	2026-12-22	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.553342+05:30	2026-12-10 20:07:38.553342+05:30
676	1	4	2026-12-22	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.556354+05:30	2026-12-10 20:07:38.556354+05:30
677	1	5	2026-12-22	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.55852+05:30	2026-12-10 20:07:38.55852+05:30
678	1	6	2026-12-22	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.55952+05:30	2026-12-10 20:07:38.55952+05:30
679	1	7	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.561677+05:30	2026-12-10 20:07:38.561677+05:30
680	1	8	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.562952+05:30	2026-12-10 20:07:38.562952+05:30
681	1	9	2026-12-22	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.563956+05:30	2026-12-10 20:07:38.563956+05:30
682	1	10	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.565014+05:30	2026-12-10 20:07:38.565014+05:30
683	1	11	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.567525+05:30	2026-12-10 20:07:38.567525+05:30
684	1	13	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.567525+05:30	2026-12-10 20:07:38.567525+05:30
685	1	14	2026-12-22	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.568826+05:30	2026-12-10 20:07:38.568826+05:30
686	1	15	2026-12-22	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.56982+05:30	2026-12-10 20:07:38.56982+05:30
687	1	16	2026-12-22	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.571979+05:30	2026-12-10 20:07:38.571979+05:30
688	1	17	2026-12-22	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.573989+05:30	2026-12-10 20:07:38.573989+05:30
689	1	18	2026-12-22	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.57599+05:30	2026-12-10 20:07:38.57599+05:30
690	1	19	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.576989+05:30	2026-12-10 20:07:38.576989+05:30
691	1	20	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.578408+05:30	2026-12-10 20:07:38.578408+05:30
692	1	21	2026-12-22	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.58041+05:30	2026-12-10 20:07:38.58041+05:30
693	1	22	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.58261+05:30	2026-12-10 20:07:38.58261+05:30
694	1	24	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.583622+05:30	2026-12-10 20:07:38.583622+05:30
695	1	25	2026-12-22	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.584822+05:30	2026-12-10 20:07:38.584822+05:30
696	1	26	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.58585+05:30	2026-12-10 20:07:38.58585+05:30
697	1	27	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.586834+05:30	2026-12-10 20:07:38.586834+05:30
698	1	28	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.588843+05:30	2026-12-10 20:07:38.588843+05:30
699	1	29	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.589831+05:30	2026-12-10 20:07:38.589831+05:30
700	1	30	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.592815+05:30	2026-12-10 20:07:38.592815+05:30
701	1	31	2026-12-22	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.593826+05:30	2026-12-10 20:07:38.593826+05:30
702	1	32	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.596054+05:30	2026-12-10 20:07:38.596054+05:30
703	1	33	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.598042+05:30	2026-12-10 20:07:38.598042+05:30
704	1	34	2026-12-22	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.599277+05:30	2026-12-10 20:07:38.599277+05:30
705	1	1	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.605537+05:30	2026-12-10 20:07:38.605537+05:30
706	1	2	2026-12-23	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.606566+05:30	2026-12-10 20:07:38.606566+05:30
707	1	3	2026-12-23	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.607562+05:30	2026-12-10 20:07:38.607562+05:30
708	1	4	2026-12-23	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.609968+05:30	2026-12-10 20:07:38.609968+05:30
709	1	5	2026-12-23	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.611075+05:30	2026-12-10 20:07:38.611075+05:30
710	1	6	2026-12-23	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.613791+05:30	2026-12-10 20:07:38.613791+05:30
711	1	7	2026-12-23	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.615857+05:30	2026-12-10 20:07:38.615857+05:30
712	1	8	2026-12-23	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.61798+05:30	2026-12-10 20:07:38.61798+05:30
713	1	9	2026-12-23	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.619569+05:30	2026-12-10 20:07:38.619569+05:30
714	1	10	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.621589+05:30	2026-12-10 20:07:38.621589+05:30
715	1	11	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.624097+05:30	2026-12-10 20:07:38.624097+05:30
716	1	13	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.625124+05:30	2026-12-10 20:07:38.625124+05:30
717	1	14	2026-12-23	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.626119+05:30	2026-12-10 20:07:38.626119+05:30
718	1	15	2026-12-23	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.627108+05:30	2026-12-10 20:07:38.627108+05:30
719	1	16	2026-12-23	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.629123+05:30	2026-12-10 20:07:38.629123+05:30
720	1	17	2026-12-23	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.630111+05:30	2026-12-10 20:07:38.630111+05:30
721	1	18	2026-12-23	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.632108+05:30	2026-12-10 20:07:38.632108+05:30
722	1	19	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.634209+05:30	2026-12-10 20:07:38.634209+05:30
723	1	20	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.635811+05:30	2026-12-10 20:07:38.635811+05:30
724	1	21	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.636815+05:30	2026-12-10 20:07:38.636815+05:30
725	1	22	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.639457+05:30	2026-12-10 20:07:38.639457+05:30
726	1	24	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.640494+05:30	2026-12-10 20:07:38.640494+05:30
727	1	25	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.64149+05:30	2026-12-10 20:07:38.64149+05:30
728	1	26	2026-12-23	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.64149+05:30	2026-12-10 20:07:38.64149+05:30
729	1	27	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.642934+05:30	2026-12-10 20:07:38.642934+05:30
730	1	28	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.645053+05:30	2026-12-10 20:07:38.645053+05:30
731	1	29	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.646077+05:30	2026-12-10 20:07:38.646077+05:30
732	1	30	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.648566+05:30	2026-12-10 20:07:38.648566+05:30
733	1	31	2026-12-23	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.65057+05:30	2026-12-10 20:07:38.65057+05:30
734	1	32	2026-12-23	Working	Standard Shift	50	\N	f	2026-12-10 20:07:38.651926+05:30	2026-12-10 20:07:38.651926+05:30
735	1	33	2026-12-23	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.65427+05:30	2026-12-10 20:07:38.65427+05:30
736	1	34	2026-12-23	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.65545+05:30	2026-12-10 20:07:38.65545+05:30
737	1	1	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.661643+05:30	2026-12-10 20:07:38.661643+05:30
738	1	2	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.663648+05:30	2026-12-10 20:07:38.663648+05:30
739	1	3	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.663648+05:30	2026-12-10 20:07:38.663648+05:30
740	1	4	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.667322+05:30	2026-12-10 20:07:38.667322+05:30
741	1	5	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.670334+05:30	2026-12-10 20:07:38.670334+05:30
742	1	6	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.67385+05:30	2026-12-10 20:07:38.67385+05:30
743	1	7	2026-12-24	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.675936+05:30	2026-12-10 20:07:38.675936+05:30
744	1	8	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.677964+05:30	2026-12-10 20:07:38.677964+05:30
745	1	9	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.679054+05:30	2026-12-10 20:07:38.679054+05:30
746	1	10	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.680059+05:30	2026-12-10 20:07:38.680059+05:30
747	1	11	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.682056+05:30	2026-12-10 20:07:38.682056+05:30
748	1	13	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.683579+05:30	2026-12-10 20:07:38.683579+05:30
749	1	14	2026-12-24	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.684657+05:30	2026-12-10 20:07:38.684657+05:30
750	1	15	2026-12-24	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.685692+05:30	2026-12-10 20:07:38.685692+05:30
751	1	16	2026-12-24	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.6873+05:30	2026-12-10 20:07:38.6873+05:30
752	1	17	2026-12-24	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.690617+05:30	2026-12-10 20:07:38.690617+05:30
753	1	18	2026-12-24	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.693062+05:30	2026-12-10 20:07:38.693062+05:30
754	1	19	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.695124+05:30	2026-12-10 20:07:38.695124+05:30
755	1	20	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.696126+05:30	2026-12-10 20:07:38.696126+05:30
756	1	21	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.696777+05:30	2026-12-10 20:07:38.696777+05:30
757	1	22	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.699181+05:30	2026-12-10 20:07:38.699181+05:30
758	1	24	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.699181+05:30	2026-12-10 20:07:38.699181+05:30
759	1	25	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.700204+05:30	2026-12-10 20:07:38.700204+05:30
760	1	26	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.701296+05:30	2026-12-10 20:07:38.701296+05:30
761	1	27	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.703378+05:30	2026-12-10 20:07:38.703378+05:30
762	1	28	2026-12-24	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.704971+05:30	2026-12-10 20:07:38.704971+05:30
763	1	29	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.706728+05:30	2026-12-10 20:07:38.706728+05:30
764	1	30	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.707358+05:30	2026-12-10 20:07:38.707358+05:30
765	1	31	2026-12-24	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.709714+05:30	2026-12-10 20:07:38.709714+05:30
766	1	32	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.710743+05:30	2026-12-10 20:07:38.710743+05:30
767	1	33	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.713028+05:30	2026-12-10 20:07:38.713028+05:30
768	1	34	2026-12-24	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.714029+05:30	2026-12-10 20:07:38.714029+05:30
769	1	1	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.718713+05:30	2026-12-10 20:07:38.718713+05:30
770	1	2	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.720012+05:30	2026-12-10 20:07:38.720012+05:30
771	1	3	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.721026+05:30	2026-12-10 20:07:38.721026+05:30
772	1	4	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.723026+05:30	2026-12-10 20:07:38.723026+05:30
773	1	5	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.724026+05:30	2026-12-10 20:07:38.724026+05:30
774	1	6	2026-12-25	Working	Standard Shift	50	\N	f	2026-12-10 20:07:38.724026+05:30	2026-12-10 20:07:38.724026+05:30
775	1	7	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.726708+05:30	2026-12-10 20:07:38.726708+05:30
776	1	8	2026-12-25	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.728708+05:30	2026-12-10 20:07:38.728708+05:30
777	1	9	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.729216+05:30	2026-12-10 20:07:38.729216+05:30
778	1	10	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.730227+05:30	2026-12-10 20:07:38.730227+05:30
779	1	11	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.731231+05:30	2026-12-10 20:07:38.731231+05:30
780	1	13	2026-12-25	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.732227+05:30	2026-12-10 20:07:38.732227+05:30
781	1	14	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.732227+05:30	2026-12-10 20:07:38.732227+05:30
782	1	15	2026-12-25	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.733737+05:30	2026-12-10 20:07:38.733737+05:30
783	1	16	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.735335+05:30	2026-12-10 20:07:38.735335+05:30
784	1	17	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.736983+05:30	2026-12-10 20:07:38.736983+05:30
785	1	18	2026-12-25	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.737984+05:30	2026-12-10 20:07:38.737984+05:30
786	1	19	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.73949+05:30	2026-12-10 20:07:38.73949+05:30
787	1	20	2026-12-25	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.740515+05:30	2026-12-10 20:07:38.740515+05:30
788	1	21	2026-12-25	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.7415+05:30	2026-12-10 20:07:38.7415+05:30
789	1	22	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.743895+05:30	2026-12-10 20:07:38.743895+05:30
790	1	24	2026-12-25	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.744895+05:30	2026-12-10 20:07:38.744895+05:30
791	1	25	2026-12-25	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.745895+05:30	2026-12-10 20:07:38.745895+05:30
792	1	26	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.746891+05:30	2026-12-10 20:07:38.746891+05:30
793	1	27	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.747895+05:30	2026-12-10 20:07:38.747895+05:30
794	1	28	2026-12-25	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.749401+05:30	2026-12-10 20:07:38.749401+05:30
795	1	29	2026-12-25	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.75057+05:30	2026-12-10 20:07:38.75057+05:30
796	1	30	2026-12-25	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.751666+05:30	2026-12-10 20:07:38.751666+05:30
797	1	31	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.752681+05:30	2026-12-10 20:07:38.752681+05:30
798	1	32	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.754667+05:30	2026-12-10 20:07:38.754667+05:30
799	1	33	2026-12-25	Public Holiday	Standard Shift	0	Public Holiday: Christmas Day	f	2026-12-10 20:07:38.755664+05:30	2026-12-10 20:07:38.755664+05:30
800	1	34	2026-12-25	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.756664+05:30	2026-12-10 20:07:38.756664+05:30
801	1	1	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.762267+05:30	2026-12-10 20:07:38.762267+05:30
802	1	2	2026-12-26	Working	Standard Shift	80	\N	f	2026-12-10 20:07:38.763272+05:30	2026-12-10 20:07:38.763272+05:30
803	1	3	2026-12-26	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.764267+05:30	2026-12-10 20:07:38.764267+05:30
804	1	4	2026-12-26	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.767665+05:30	2026-12-10 20:07:38.767665+05:30
805	1	5	2026-12-26	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.770182+05:30	2026-12-10 20:07:38.770182+05:30
806	1	6	2026-12-26	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.772827+05:30	2026-12-10 20:07:38.772827+05:30
807	1	7	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.775123+05:30	2026-12-10 20:07:38.775123+05:30
808	1	8	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.77842+05:30	2026-12-10 20:07:38.77842+05:30
809	1	9	2026-12-26	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.779416+05:30	2026-12-10 20:07:38.779416+05:30
810	1	10	2026-12-26	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.780926+05:30	2026-12-10 20:07:38.780926+05:30
811	1	11	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.782936+05:30	2026-12-10 20:07:38.782936+05:30
812	1	13	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.785031+05:30	2026-12-10 20:07:38.785031+05:30
813	1	14	2026-12-26	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.785031+05:30	2026-12-10 20:07:38.785031+05:30
814	1	15	2026-12-26	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.786521+05:30	2026-12-10 20:07:38.786521+05:30
815	1	16	2026-12-26	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.788551+05:30	2026-12-10 20:07:38.788551+05:30
816	1	17	2026-12-26	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.79106+05:30	2026-12-10 20:07:38.79106+05:30
817	1	18	2026-12-26	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.792855+05:30	2026-12-10 20:07:38.792855+05:30
818	1	19	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.794856+05:30	2026-12-10 20:07:38.794856+05:30
819	1	20	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.797172+05:30	2026-12-10 20:07:38.797172+05:30
820	1	21	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.799172+05:30	2026-12-10 20:07:38.799172+05:30
821	1	22	2026-12-26	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.800691+05:30	2026-12-10 20:07:38.800691+05:30
822	1	24	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.801701+05:30	2026-12-10 20:07:38.801701+05:30
823	1	25	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.802211+05:30	2026-12-10 20:07:38.802211+05:30
824	1	26	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.80374+05:30	2026-12-10 20:07:38.80374+05:30
825	1	27	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.805126+05:30	2026-12-10 20:07:38.805126+05:30
826	1	28	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.807137+05:30	2026-12-10 20:07:38.807137+05:30
827	1	29	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.808139+05:30	2026-12-10 20:07:38.808139+05:30
828	1	30	2026-12-26	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.810136+05:30	2026-12-10 20:07:38.810136+05:30
829	1	31	2026-12-26	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.812152+05:30	2026-12-10 20:07:38.812152+05:30
830	1	32	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.812661+05:30	2026-12-10 20:07:38.812661+05:30
831	1	33	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.813672+05:30	2026-12-10 20:07:38.813672+05:30
832	1	34	2026-12-26	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.814812+05:30	2026-12-10 20:07:38.814812+05:30
833	1	1	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.819324+05:30	2026-12-10 20:07:38.819324+05:30
834	1	2	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.820325+05:30	2026-12-10 20:07:38.820325+05:30
835	1	3	2026-12-27	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.820325+05:30	2026-12-10 20:07:38.820325+05:30
836	1	4	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.821504+05:30	2026-12-10 20:07:38.821504+05:30
837	1	5	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.823011+05:30	2026-12-10 20:07:38.823011+05:30
838	1	6	2026-12-27	Working	Standard Shift	50	\N	f	2026-12-10 20:07:38.824318+05:30	2026-12-10 20:07:38.824318+05:30
839	1	7	2026-12-27	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.825315+05:30	2026-12-10 20:07:38.825315+05:30
840	1	8	2026-12-27	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.82658+05:30	2026-12-10 20:07:38.82658+05:30
841	1	9	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.827953+05:30	2026-12-10 20:07:38.827953+05:30
842	1	10	2026-12-27	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.828974+05:30	2026-12-10 20:07:38.828974+05:30
843	1	11	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.828974+05:30	2026-12-10 20:07:38.828974+05:30
844	1	13	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.830323+05:30	2026-12-10 20:07:38.830323+05:30
845	1	14	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.831337+05:30	2026-12-10 20:07:38.831337+05:30
846	1	15	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.831337+05:30	2026-12-10 20:07:38.831337+05:30
847	1	16	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.833448+05:30	2026-12-10 20:07:38.833448+05:30
848	1	17	2026-12-27	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.833971+05:30	2026-12-10 20:07:38.833971+05:30
849	1	18	2026-12-27	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.835321+05:30	2026-12-10 20:07:38.835321+05:30
850	1	19	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.83732+05:30	2026-12-10 20:07:38.83732+05:30
851	1	20	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.838668+05:30	2026-12-10 20:07:38.838668+05:30
852	1	21	2026-12-27	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.838668+05:30	2026-12-10 20:07:38.838668+05:30
853	1	22	2026-12-27	Weekly Off	Standard Shift	0	Assigned brand-processes do not operate on this date.	f	2026-12-10 20:07:38.84117+05:30	2026-12-10 20:07:38.84117+05:30
854	1	24	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.842171+05:30	2026-12-10 20:07:38.842171+05:30
855	1	25	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.843171+05:30	2026-12-10 20:07:38.843171+05:30
856	1	26	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.84368+05:30	2026-12-10 20:07:38.84368+05:30
857	1	27	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.845747+05:30	2026-12-10 20:07:38.845747+05:30
858	1	28	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.846747+05:30	2026-12-10 20:07:38.846747+05:30
859	1	29	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.848131+05:30	2026-12-10 20:07:38.848131+05:30
860	1	30	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.849128+05:30	2026-12-10 20:07:38.849128+05:30
861	1	31	2026-12-27	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.851707+05:30	2026-12-10 20:07:38.851707+05:30
862	1	32	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.852707+05:30	2026-12-10 20:07:38.852707+05:30
863	1	33	2026-12-27	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.854216+05:30	2026-12-10 20:07:38.854216+05:30
864	1	34	2026-12-27	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.855245+05:30	2026-12-10 20:07:38.855245+05:30
865	1	1	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.861511+05:30	2026-12-10 20:07:38.861511+05:30
866	1	2	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.862788+05:30	2026-12-10 20:07:38.862788+05:30
867	1	3	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.864888+05:30	2026-12-10 20:07:38.864888+05:30
868	1	4	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.867408+05:30	2026-12-10 20:07:38.867408+05:30
869	1	5	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.869413+05:30	2026-12-10 20:07:38.869413+05:30
870	1	6	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.871412+05:30	2026-12-10 20:07:38.871412+05:30
871	1	7	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.873416+05:30	2026-12-10 20:07:38.873416+05:30
872	1	8	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.876556+05:30	2026-12-10 20:07:38.876556+05:30
873	1	9	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.877554+05:30	2026-12-10 20:07:38.877554+05:30
874	1	10	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.878581+05:30	2026-12-10 20:07:38.878581+05:30
875	1	11	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.880581+05:30	2026-12-10 20:07:38.880581+05:30
876	1	13	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.881581+05:30	2026-12-10 20:07:38.881581+05:30
877	1	14	2026-12-28	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.88258+05:30	2026-12-10 20:07:38.88258+05:30
878	1	15	2026-12-28	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.88358+05:30	2026-12-10 20:07:38.88358+05:30
879	1	16	2026-12-28	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.885821+05:30	2026-12-10 20:07:38.885821+05:30
880	1	17	2026-12-28	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.887918+05:30	2026-12-10 20:07:38.887918+05:30
881	1	18	2026-12-28	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.889918+05:30	2026-12-10 20:07:38.889918+05:30
882	1	19	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.891919+05:30	2026-12-10 20:07:38.891919+05:30
883	1	20	2026-12-28	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.892919+05:30	2026-12-10 20:07:38.892919+05:30
884	1	21	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.89398+05:30	2026-12-10 20:07:38.89398+05:30
885	1	22	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.896098+05:30	2026-12-10 20:07:38.896098+05:30
886	1	24	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.897119+05:30	2026-12-10 20:07:38.897119+05:30
887	1	25	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.898133+05:30	2026-12-10 20:07:38.898133+05:30
888	1	26	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.898133+05:30	2026-12-10 20:07:38.898133+05:30
889	1	27	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.900713+05:30	2026-12-10 20:07:38.900713+05:30
890	1	28	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.901789+05:30	2026-12-10 20:07:38.901789+05:30
891	1	29	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.904803+05:30	2026-12-10 20:07:38.904803+05:30
892	1	30	2026-12-28	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.906495+05:30	2026-12-10 20:07:38.906495+05:30
893	1	31	2026-12-28	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.907718+05:30	2026-12-10 20:07:38.907718+05:30
894	1	32	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.909881+05:30	2026-12-10 20:07:38.909881+05:30
895	1	33	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.910896+05:30	2026-12-10 20:07:38.910896+05:30
896	1	34	2026-12-28	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.911885+05:30	2026-12-10 20:07:38.911885+05:30
897	1	1	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.91821+05:30	2026-12-10 20:07:38.91821+05:30
898	1	2	2026-12-29	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.919239+05:30	2026-12-10 20:07:38.919239+05:30
899	1	3	2026-12-29	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.920251+05:30	2026-12-10 20:07:38.920251+05:30
900	1	4	2026-12-29	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.923804+05:30	2026-12-10 20:07:38.923804+05:30
901	1	5	2026-12-29	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.92663+05:30	2026-12-10 20:07:38.92663+05:30
902	1	6	2026-12-29	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.929345+05:30	2026-12-10 20:07:38.929345+05:30
903	1	7	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.931334+05:30	2026-12-10 20:07:38.931334+05:30
904	1	8	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.932771+05:30	2026-12-10 20:07:38.932771+05:30
905	1	9	2026-12-29	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.933771+05:30	2026-12-10 20:07:38.933771+05:30
906	1	10	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.935307+05:30	2026-12-10 20:07:38.935307+05:30
907	1	11	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.93751+05:30	2026-12-10 20:07:38.93751+05:30
908	1	13	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.938537+05:30	2026-12-10 20:07:38.938537+05:30
909	1	14	2026-12-29	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.939549+05:30	2026-12-10 20:07:38.939549+05:30
910	1	15	2026-12-29	Working	Standard Shift	90	\N	f	2026-12-10 20:07:38.940822+05:30	2026-12-10 20:07:38.940822+05:30
911	1	16	2026-12-29	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.943979+05:30	2026-12-10 20:07:38.943979+05:30
912	1	17	2026-12-29	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.945984+05:30	2026-12-10 20:07:38.945984+05:30
913	1	18	2026-12-29	Working	Standard Shift	70	\N	f	2026-12-10 20:07:38.948092+05:30	2026-12-10 20:07:38.948092+05:30
914	1	19	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.949102+05:30	2026-12-10 20:07:38.949102+05:30
915	1	20	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.950612+05:30	2026-12-10 20:07:38.950612+05:30
916	1	21	2026-12-29	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.951641+05:30	2026-12-10 20:07:38.951641+05:30
917	1	22	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.954614+05:30	2026-12-10 20:07:38.954614+05:30
918	1	24	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.957+05:30	2026-12-10 20:07:38.957+05:30
919	1	25	2026-12-29	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.958001+05:30	2026-12-10 20:07:38.958001+05:30
920	1	26	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.958512+05:30	2026-12-10 20:07:38.958512+05:30
921	1	27	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.959542+05:30	2026-12-10 20:07:38.959542+05:30
922	1	28	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.961681+05:30	2026-12-10 20:07:38.961681+05:30
923	1	29	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.963713+05:30	2026-12-10 20:07:38.963713+05:30
924	1	30	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.965209+05:30	2026-12-10 20:07:38.965209+05:30
925	1	31	2026-12-29	Working	Standard Shift	60	\N	f	2026-12-10 20:07:38.967242+05:30	2026-12-10 20:07:38.967242+05:30
926	1	32	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.968826+05:30	2026-12-10 20:07:38.968826+05:30
927	1	33	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.969836+05:30	2026-12-10 20:07:38.969836+05:30
928	1	34	2026-12-29	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.971187+05:30	2026-12-10 20:07:38.971187+05:30
929	1	1	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.977288+05:30	2026-12-10 20:07:38.977288+05:30
930	1	2	2026-12-30	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.978797+05:30	2026-12-10 20:07:38.978797+05:30
931	1	3	2026-12-30	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:38.9794+05:30	2026-12-10 20:07:38.9794+05:30
932	1	4	2026-12-30	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.982004+05:30	2026-12-10 20:07:38.982004+05:30
933	1	5	2026-12-30	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.983006+05:30	2026-12-10 20:07:38.983006+05:30
934	1	6	2026-12-30	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.986128+05:30	2026-12-10 20:07:38.986128+05:30
935	1	7	2026-12-30	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.987796+05:30	2026-12-10 20:07:38.987796+05:30
936	1	8	2026-12-30	Working	Standard Shift	40	\N	f	2026-12-10 20:07:38.990989+05:30	2026-12-10 20:07:38.990989+05:30
937	1	9	2026-12-30	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.992989+05:30	2026-12-10 20:07:38.992989+05:30
938	1	10	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.99515+05:30	2026-12-10 20:07:38.99515+05:30
939	1	11	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.997488+05:30	2026-12-10 20:07:38.997488+05:30
940	1	13	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:38.998487+05:30	2026-12-10 20:07:38.998487+05:30
941	1	14	2026-12-30	Working	Standard Shift	100	\N	f	2026-12-10 20:07:38.998487+05:30	2026-12-10 20:07:38.998487+05:30
942	1	15	2026-12-30	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:39.000606+05:30	2026-12-10 20:07:39.000606+05:30
943	1	16	2026-12-30	Working	Standard Shift	70	\N	f	2026-12-10 20:07:39.002924+05:30	2026-12-10 20:07:39.002924+05:30
944	1	17	2026-12-30	Working	Standard Shift	70	\N	f	2026-12-10 20:07:39.003935+05:30	2026-12-10 20:07:39.003935+05:30
945	1	18	2026-12-30	Working	Standard Shift	70	\N	f	2026-12-10 20:07:39.005257+05:30	2026-12-10 20:07:39.005257+05:30
946	1	19	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.007257+05:30	2026-12-10 20:07:39.007257+05:30
947	1	20	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.008729+05:30	2026-12-10 20:07:39.008729+05:30
948	1	21	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.010864+05:30	2026-12-10 20:07:39.010864+05:30
949	1	22	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.011876+05:30	2026-12-10 20:07:39.011876+05:30
950	1	24	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.012987+05:30	2026-12-10 20:07:39.012987+05:30
951	1	25	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.014003+05:30	2026-12-10 20:07:39.014003+05:30
952	1	26	2026-12-30	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:39.015003+05:30	2026-12-10 20:07:39.015003+05:30
953	1	27	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.017497+05:30	2026-12-10 20:07:39.017497+05:30
954	1	28	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.018685+05:30	2026-12-10 20:07:39.018685+05:30
955	1	29	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.020736+05:30	2026-12-10 20:07:39.020736+05:30
956	1	30	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.022374+05:30	2026-12-10 20:07:39.022374+05:30
957	1	31	2026-12-30	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.024406+05:30	2026-12-10 20:07:39.024406+05:30
958	1	32	2026-12-30	Working	Standard Shift	50	\N	f	2026-12-10 20:07:39.025914+05:30	2026-12-10 20:07:39.025914+05:30
959	1	33	2026-12-30	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.027947+05:30	2026-12-10 20:07:39.027947+05:30
960	1	34	2026-12-30	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:39.028964+05:30	2026-12-10 20:07:39.028964+05:30
961	1	1	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.036099+05:30	2026-12-10 20:07:39.036099+05:30
962	1	2	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.037099+05:30	2026-12-10 20:07:39.037099+05:30
963	1	3	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.038095+05:30	2026-12-10 20:07:39.038095+05:30
964	1	4	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.040096+05:30	2026-12-10 20:07:39.040096+05:30
965	1	5	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.043227+05:30	2026-12-10 20:07:39.043227+05:30
966	1	6	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.045226+05:30	2026-12-10 20:07:39.045226+05:30
967	1	7	2026-12-31	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:39.048227+05:30	2026-12-10 20:07:39.048227+05:30
968	1	8	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.050228+05:30	2026-12-10 20:07:39.050228+05:30
969	1	9	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.050737+05:30	2026-12-10 20:07:39.050737+05:30
970	1	10	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.052852+05:30	2026-12-10 20:07:39.052852+05:30
971	1	11	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.054867+05:30	2026-12-10 20:07:39.054867+05:30
972	1	13	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.055867+05:30	2026-12-10 20:07:39.055867+05:30
973	1	14	2026-12-31	Working	Standard Shift	100	\N	f	2026-12-10 20:07:39.056863+05:30	2026-12-10 20:07:39.056863+05:30
974	1	15	2026-12-31	Working	Standard Shift	90	\N	f	2026-12-10 20:07:39.057862+05:30	2026-12-10 20:07:39.057862+05:30
975	1	16	2026-12-31	Working	Standard Shift	70	\N	f	2026-12-10 20:07:39.059863+05:30	2026-12-10 20:07:39.059863+05:30
976	1	17	2026-12-31	Working	Standard Shift	70	\N	f	2026-12-10 20:07:39.062863+05:30	2026-12-10 20:07:39.062863+05:30
977	1	18	2026-12-31	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:39.063371+05:30	2026-12-10 20:07:39.063371+05:30
978	1	19	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.065743+05:30	2026-12-10 20:07:39.065743+05:30
979	1	20	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.067253+05:30	2026-12-10 20:07:39.067253+05:30
980	1	21	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.068264+05:30	2026-12-10 20:07:39.068264+05:30
981	1	22	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.070314+05:30	2026-12-10 20:07:39.070314+05:30
982	1	24	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.071308+05:30	2026-12-10 20:07:39.071308+05:30
983	1	25	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.072303+05:30	2026-12-10 20:07:39.072303+05:30
984	1	26	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.0738+05:30	2026-12-10 20:07:39.0738+05:30
985	1	27	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.075109+05:30	2026-12-10 20:07:39.075109+05:30
986	1	28	2026-12-31	Weekly Off	Standard Shift	0	Scheduled weekly off.	f	2026-12-10 20:07:39.077111+05:30	2026-12-10 20:07:39.077111+05:30
987	1	29	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.07811+05:30	2026-12-10 20:07:39.07811+05:30
988	1	30	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.079345+05:30	2026-12-10 20:07:39.079345+05:30
989	1	31	2026-12-31	Working	Standard Shift	60	\N	f	2026-12-10 20:07:39.081401+05:30	2026-12-10 20:07:39.081401+05:30
990	1	32	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.083401+05:30	2026-12-10 20:07:39.083401+05:30
991	1	33	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.084543+05:30	2026-12-10 20:07:39.084543+05:30
992	1	34	2026-12-31	Unassigned	Standard Shift	0	Available but not assigned to an operating process requirement.	f	2026-12-10 20:07:39.085647+05:30	2026-12-10 20:07:39.085647+05:30
\.


--
-- Data for Name: roster_entry_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roster_entry_assignments (id, roster_entry_id, brand_process_id, employee_assignment_id, allocated_workload, is_backup, created_at, updated_at) FROM stdin;
1	2	3	3	20	f	2026-12-10 20:07:37.371885+05:30	2026-12-10 20:07:37.371885+05:30
2	2	4	4	20	f	2026-12-10 20:07:37.371885+05:30	2026-12-10 20:07:37.371885+05:30
3	2	2	2	25	f	2026-12-10 20:07:37.371885+05:30	2026-12-10 20:07:37.371885+05:30
4	2	1	1	35	f	2026-12-10 20:07:37.371885+05:30	2026-12-10 20:07:37.371885+05:30
5	3	6	6	30	f	2026-12-10 20:07:37.378898+05:30	2026-12-10 20:07:37.378898+05:30
6	3	5	5	40	f	2026-12-10 20:07:37.378898+05:30	2026-12-10 20:07:37.378898+05:30
7	3	7	7	30	f	2026-12-10 20:07:37.378898+05:30	2026-12-10 20:07:37.378898+05:30
8	4	8	8	35	f	2026-12-10 20:07:37.381107+05:30	2026-12-10 20:07:37.381107+05:30
9	4	9	9	25	f	2026-12-10 20:07:37.381107+05:30	2026-12-10 20:07:37.381107+05:30
10	4	10	10	20	f	2026-12-10 20:07:37.381107+05:30	2026-12-10 20:07:37.381107+05:30
11	4	11	11	20	f	2026-12-10 20:07:37.381107+05:30	2026-12-10 20:07:37.381107+05:30
12	5	12	12	40	f	2026-12-10 20:07:37.384234+05:30	2026-12-10 20:07:37.384234+05:30
13	5	13	13	30	f	2026-12-10 20:07:37.384234+05:30	2026-12-10 20:07:37.384234+05:30
14	5	14	14	30	f	2026-12-10 20:07:37.384234+05:30	2026-12-10 20:07:37.384234+05:30
15	9	22	22	30	f	2026-12-10 20:07:37.389058+05:30	2026-12-10 20:07:37.389058+05:30
16	9	23	23	20	f	2026-12-10 20:07:37.389058+05:30	2026-12-10 20:07:37.389058+05:30
17	9	24	24	30	f	2026-12-10 20:07:37.389058+05:30	2026-12-10 20:07:37.389058+05:30
18	9	25	25	20	f	2026-12-10 20:07:37.389058+05:30	2026-12-10 20:07:37.389058+05:30
19	13	18	18	35	f	2026-12-10 20:07:37.394629+05:30	2026-12-10 20:07:37.394629+05:30
20	13	19	19	25	f	2026-12-10 20:07:37.394629+05:30	2026-12-10 20:07:37.394629+05:30
21	13	20	20	20	f	2026-12-10 20:07:37.394629+05:30	2026-12-10 20:07:37.394629+05:30
22	13	21	21	20	f	2026-12-10 20:07:37.394629+05:30	2026-12-10 20:07:37.394629+05:30
23	14	29	27	30	f	2026-12-10 20:07:37.396742+05:30	2026-12-10 20:07:37.396742+05:30
24	14	26	26	60	f	2026-12-10 20:07:37.396742+05:30	2026-12-10 20:07:37.396742+05:30
25	15	28	31	70	f	2026-12-10 20:07:37.399215+05:30	2026-12-10 20:07:37.399215+05:30
26	17	26	28	70	f	2026-12-10 20:07:37.40242+05:30	2026-12-10 20:07:37.40242+05:30
27	18	29	32	60	f	2026-12-10 20:07:37.404432+05:30	2026-12-10 20:07:37.404432+05:30
28	19	26	29	60	f	2026-12-10 20:07:37.406446+05:30	2026-12-10 20:07:37.406446+05:30
29	20	27	49	40	f	2026-12-10 20:07:37.407946+05:30	2026-12-10 20:07:37.407946+05:30
30	24	31	37	60	f	2026-12-10 20:07:37.41312+05:30	2026-12-10 20:07:37.41312+05:30
31	25	32	38	60	f	2026-12-10 20:07:37.415232+05:30	2026-12-10 20:07:37.415232+05:30
32	26	30	34	60	f	2026-12-10 20:07:37.417167+05:30	2026-12-10 20:07:37.417167+05:30
33	27	30	35	60	f	2026-12-10 20:07:37.418465+05:30	2026-12-10 20:07:37.418465+05:30
34	28	30	36	60	f	2026-12-10 20:07:37.420476+05:30	2026-12-10 20:07:37.420476+05:30
35	29	33	39	60	f	2026-12-10 20:07:37.422596+05:30	2026-12-10 20:07:37.422596+05:30
36	34	3	3	20	f	2026-12-10 20:07:37.434566+05:30	2026-12-10 20:07:37.434566+05:30
37	34	4	4	20	f	2026-12-10 20:07:37.434566+05:30	2026-12-10 20:07:37.434566+05:30
38	34	2	2	25	f	2026-12-10 20:07:37.434566+05:30	2026-12-10 20:07:37.434566+05:30
39	34	1	1	35	f	2026-12-10 20:07:37.434566+05:30	2026-12-10 20:07:37.434566+05:30
40	36	8	8	35	f	2026-12-10 20:07:37.437799+05:30	2026-12-10 20:07:37.437799+05:30
41	36	9	9	25	f	2026-12-10 20:07:37.437799+05:30	2026-12-10 20:07:37.437799+05:30
42	36	10	10	20	f	2026-12-10 20:07:37.437799+05:30	2026-12-10 20:07:37.437799+05:30
43	36	11	11	20	f	2026-12-10 20:07:37.437799+05:30	2026-12-10 20:07:37.437799+05:30
44	37	12	12	40	f	2026-12-10 20:07:37.440096+05:30	2026-12-10 20:07:37.440096+05:30
45	37	13	13	30	f	2026-12-10 20:07:37.440096+05:30	2026-12-10 20:07:37.440096+05:30
46	37	14	14	30	f	2026-12-10 20:07:37.440096+05:30	2026-12-10 20:07:37.440096+05:30
47	38	15	15	50	f	2026-12-10 20:07:37.443523+05:30	2026-12-10 20:07:37.443523+05:30
48	38	16	16	25	f	2026-12-10 20:07:37.443523+05:30	2026-12-10 20:07:37.443523+05:30
49	38	17	17	25	f	2026-12-10 20:07:37.443523+05:30	2026-12-10 20:07:37.443523+05:30
50	39	7	44	40	f	2026-12-10 20:07:37.445585+05:30	2026-12-10 20:07:37.445585+05:30
51	40	5	45	40	f	2026-12-10 20:07:37.446641+05:30	2026-12-10 20:07:37.446641+05:30
52	41	22	22	30	f	2026-12-10 20:07:37.448641+05:30	2026-12-10 20:07:37.448641+05:30
53	41	23	23	20	f	2026-12-10 20:07:37.448641+05:30	2026-12-10 20:07:37.448641+05:30
54	41	24	24	30	f	2026-12-10 20:07:37.448641+05:30	2026-12-10 20:07:37.448641+05:30
55	41	25	25	20	f	2026-12-10 20:07:37.448641+05:30	2026-12-10 20:07:37.448641+05:30
56	45	18	18	35	f	2026-12-10 20:07:37.454191+05:30	2026-12-10 20:07:37.454191+05:30
57	45	19	19	25	f	2026-12-10 20:07:37.454191+05:30	2026-12-10 20:07:37.454191+05:30
58	45	20	20	20	f	2026-12-10 20:07:37.454191+05:30	2026-12-10 20:07:37.454191+05:30
59	45	21	21	20	f	2026-12-10 20:07:37.454191+05:30	2026-12-10 20:07:37.454191+05:30
60	47	28	31	70	f	2026-12-10 20:07:37.457274+05:30	2026-12-10 20:07:37.457274+05:30
61	48	27	30	70	f	2026-12-10 20:07:37.458773+05:30	2026-12-10 20:07:37.458773+05:30
62	49	26	28	70	f	2026-12-10 20:07:37.460787+05:30	2026-12-10 20:07:37.460787+05:30
63	50	29	32	60	f	2026-12-10 20:07:37.462897+05:30	2026-12-10 20:07:37.462897+05:30
64	51	26	29	60	f	2026-12-10 20:07:37.464404+05:30	2026-12-10 20:07:37.464404+05:30
65	55	30	33	60	f	2026-12-10 20:07:37.469149+05:30	2026-12-10 20:07:37.469149+05:30
66	57	32	38	60	f	2026-12-10 20:07:37.471257+05:30	2026-12-10 20:07:37.471257+05:30
67	58	30	34	60	f	2026-12-10 20:07:37.473527+05:30	2026-12-10 20:07:37.473527+05:30
68	59	30	35	60	f	2026-12-10 20:07:37.474918+05:30	2026-12-10 20:07:37.474918+05:30
69	60	30	36	60	f	2026-12-10 20:07:37.477282+05:30	2026-12-10 20:07:37.477282+05:30
70	61	33	39	60	f	2026-12-10 20:07:37.479377+05:30	2026-12-10 20:07:37.479377+05:30
71	62	31	40	50	f	2026-12-10 20:07:37.481589+05:30	2026-12-10 20:07:37.481589+05:30
72	66	3	3	20	f	2026-12-10 20:07:37.492382+05:30	2026-12-10 20:07:37.492382+05:30
73	66	4	4	20	f	2026-12-10 20:07:37.492382+05:30	2026-12-10 20:07:37.492382+05:30
74	66	2	2	25	f	2026-12-10 20:07:37.492382+05:30	2026-12-10 20:07:37.492382+05:30
75	66	1	1	35	f	2026-12-10 20:07:37.492382+05:30	2026-12-10 20:07:37.492382+05:30
76	67	6	6	30	f	2026-12-10 20:07:37.497577+05:30	2026-12-10 20:07:37.497577+05:30
77	67	7	7	30	f	2026-12-10 20:07:37.497577+05:30	2026-12-10 20:07:37.497577+05:30
78	67	5	5	40	f	2026-12-10 20:07:37.497577+05:30	2026-12-10 20:07:37.497577+05:30
79	68	8	8	35	f	2026-12-10 20:07:37.499576+05:30	2026-12-10 20:07:37.499576+05:30
80	68	9	9	25	f	2026-12-10 20:07:37.499576+05:30	2026-12-10 20:07:37.499576+05:30
81	68	10	10	20	f	2026-12-10 20:07:37.499576+05:30	2026-12-10 20:07:37.499576+05:30
82	68	11	11	20	f	2026-12-10 20:07:37.499576+05:30	2026-12-10 20:07:37.499576+05:30
83	69	12	12	40	f	2026-12-10 20:07:37.502489+05:30	2026-12-10 20:07:37.502489+05:30
84	69	13	13	30	f	2026-12-10 20:07:37.502489+05:30	2026-12-10 20:07:37.502489+05:30
85	69	14	14	30	f	2026-12-10 20:07:37.502489+05:30	2026-12-10 20:07:37.502489+05:30
86	70	15	15	50	f	2026-12-10 20:07:37.505284+05:30	2026-12-10 20:07:37.505284+05:30
87	70	16	16	25	f	2026-12-10 20:07:37.505284+05:30	2026-12-10 20:07:37.505284+05:30
88	70	17	17	25	f	2026-12-10 20:07:37.505284+05:30	2026-12-10 20:07:37.505284+05:30
89	73	22	22	30	f	2026-12-10 20:07:37.509077+05:30	2026-12-10 20:07:37.509077+05:30
90	73	23	23	20	f	2026-12-10 20:07:37.509077+05:30	2026-12-10 20:07:37.509077+05:30
91	73	24	24	30	f	2026-12-10 20:07:37.509077+05:30	2026-12-10 20:07:37.509077+05:30
92	73	25	25	20	f	2026-12-10 20:07:37.509077+05:30	2026-12-10 20:07:37.509077+05:30
93	77	18	18	35	f	2026-12-10 20:07:37.514141+05:30	2026-12-10 20:07:37.514141+05:30
94	77	19	19	25	f	2026-12-10 20:07:37.514141+05:30	2026-12-10 20:07:37.514141+05:30
95	77	20	20	20	f	2026-12-10 20:07:37.514141+05:30	2026-12-10 20:07:37.514141+05:30
96	77	21	21	20	f	2026-12-10 20:07:37.514141+05:30	2026-12-10 20:07:37.514141+05:30
97	78	29	27	30	f	2026-12-10 20:07:37.517257+05:30	2026-12-10 20:07:37.517257+05:30
98	78	26	26	60	f	2026-12-10 20:07:37.517257+05:30	2026-12-10 20:07:37.517257+05:30
99	79	28	31	70	f	2026-12-10 20:07:37.51961+05:30	2026-12-10 20:07:37.51961+05:30
100	80	27	30	70	f	2026-12-10 20:07:37.520988+05:30	2026-12-10 20:07:37.520988+05:30
101	82	29	32	60	f	2026-12-10 20:07:37.523317+05:30	2026-12-10 20:07:37.523317+05:30
102	83	26	29	60	f	2026-12-10 20:07:37.525835+05:30	2026-12-10 20:07:37.525835+05:30
103	87	30	33	60	f	2026-12-10 20:07:37.530515+05:30	2026-12-10 20:07:37.530515+05:30
104	88	31	37	60	f	2026-12-10 20:07:37.531511+05:30	2026-12-10 20:07:37.531511+05:30
105	89	32	38	60	f	2026-12-10 20:07:37.533545+05:30	2026-12-10 20:07:37.533545+05:30
106	91	30	35	60	f	2026-12-10 20:07:37.536968+05:30	2026-12-10 20:07:37.536968+05:30
107	92	30	36	60	f	2026-12-10 20:07:37.537997+05:30	2026-12-10 20:07:37.537997+05:30
108	93	33	39	60	f	2026-12-10 20:07:37.540107+05:30	2026-12-10 20:07:37.540107+05:30
109	98	3	3	20	f	2026-12-10 20:07:37.551722+05:30	2026-12-10 20:07:37.551722+05:30
110	98	4	4	20	f	2026-12-10 20:07:37.551722+05:30	2026-12-10 20:07:37.551722+05:30
111	98	2	2	25	f	2026-12-10 20:07:37.551722+05:30	2026-12-10 20:07:37.551722+05:30
112	98	1	1	35	f	2026-12-10 20:07:37.551722+05:30	2026-12-10 20:07:37.551722+05:30
113	99	5	5	40	f	2026-12-10 20:07:37.554408+05:30	2026-12-10 20:07:37.554408+05:30
114	99	6	6	30	f	2026-12-10 20:07:37.554408+05:30	2026-12-10 20:07:37.554408+05:30
115	99	7	7	30	f	2026-12-10 20:07:37.554408+05:30	2026-12-10 20:07:37.554408+05:30
116	100	8	8	35	f	2026-12-10 20:07:37.555453+05:30	2026-12-10 20:07:37.555453+05:30
117	100	9	9	25	f	2026-12-10 20:07:37.555453+05:30	2026-12-10 20:07:37.555453+05:30
118	100	10	10	20	f	2026-12-10 20:07:37.555453+05:30	2026-12-10 20:07:37.555453+05:30
119	100	11	11	20	f	2026-12-10 20:07:37.555453+05:30	2026-12-10 20:07:37.555453+05:30
120	101	12	12	40	f	2026-12-10 20:07:37.558625+05:30	2026-12-10 20:07:37.558625+05:30
121	101	13	13	30	f	2026-12-10 20:07:37.558625+05:30	2026-12-10 20:07:37.558625+05:30
122	101	14	14	30	f	2026-12-10 20:07:37.558625+05:30	2026-12-10 20:07:37.558625+05:30
123	102	15	15	50	f	2026-12-10 20:07:37.565471+05:30	2026-12-10 20:07:37.565471+05:30
124	102	16	16	25	f	2026-12-10 20:07:37.565471+05:30	2026-12-10 20:07:37.565471+05:30
125	102	17	17	25	f	2026-12-10 20:07:37.565471+05:30	2026-12-10 20:07:37.565471+05:30
126	105	22	22	30	f	2026-12-10 20:07:37.570224+05:30	2026-12-10 20:07:37.570224+05:30
127	105	23	23	20	f	2026-12-10 20:07:37.570224+05:30	2026-12-10 20:07:37.570224+05:30
128	105	24	24	30	f	2026-12-10 20:07:37.570224+05:30	2026-12-10 20:07:37.570224+05:30
129	105	25	25	20	f	2026-12-10 20:07:37.570224+05:30	2026-12-10 20:07:37.570224+05:30
130	109	18	18	35	f	2026-12-10 20:07:37.57709+05:30	2026-12-10 20:07:37.57709+05:30
131	109	19	19	25	f	2026-12-10 20:07:37.57709+05:30	2026-12-10 20:07:37.57709+05:30
132	109	20	20	20	f	2026-12-10 20:07:37.57709+05:30	2026-12-10 20:07:37.57709+05:30
133	109	21	21	20	f	2026-12-10 20:07:37.57709+05:30	2026-12-10 20:07:37.57709+05:30
134	110	29	27	30	f	2026-12-10 20:07:37.579878+05:30	2026-12-10 20:07:37.579878+05:30
135	110	26	26	60	f	2026-12-10 20:07:37.579878+05:30	2026-12-10 20:07:37.579878+05:30
136	111	28	31	70	f	2026-12-10 20:07:37.581392+05:30	2026-12-10 20:07:37.581392+05:30
137	112	27	30	70	f	2026-12-10 20:07:37.582393+05:30	2026-12-10 20:07:37.582393+05:30
138	113	26	28	70	f	2026-12-10 20:07:37.584909+05:30	2026-12-10 20:07:37.584909+05:30
139	114	29	32	60	f	2026-12-10 20:07:37.586908+05:30	2026-12-10 20:07:37.586908+05:30
140	115	26	29	60	f	2026-12-10 20:07:37.589435+05:30	2026-12-10 20:07:37.589435+05:30
141	119	30	33	60	f	2026-12-10 20:07:37.595139+05:30	2026-12-10 20:07:37.595139+05:30
142	120	31	37	60	f	2026-12-10 20:07:37.597154+05:30	2026-12-10 20:07:37.597154+05:30
143	121	32	38	60	f	2026-12-10 20:07:37.59914+05:30	2026-12-10 20:07:37.59914+05:30
144	122	30	34	60	f	2026-12-10 20:07:37.602443+05:30	2026-12-10 20:07:37.602443+05:30
145	124	30	36	60	f	2026-12-10 20:07:37.605+05:30	2026-12-10 20:07:37.605+05:30
146	125	33	39	60	f	2026-12-10 20:07:37.607001+05:30	2026-12-10 20:07:37.607001+05:30
147	130	2	2	25	f	2026-12-10 20:07:37.619655+05:30	2026-12-10 20:07:37.619655+05:30
148	130	4	4	20	f	2026-12-10 20:07:37.619655+05:30	2026-12-10 20:07:37.619655+05:30
149	130	1	1	35	f	2026-12-10 20:07:37.619655+05:30	2026-12-10 20:07:37.619655+05:30
150	131	6	6	30	f	2026-12-10 20:07:37.622862+05:30	2026-12-10 20:07:37.622862+05:30
151	131	5	5	40	f	2026-12-10 20:07:37.622862+05:30	2026-12-10 20:07:37.622862+05:30
152	131	7	7	30	f	2026-12-10 20:07:37.622862+05:30	2026-12-10 20:07:37.622862+05:30
153	132	8	8	35	f	2026-12-10 20:07:37.624875+05:30	2026-12-10 20:07:37.624875+05:30
154	132	9	9	25	f	2026-12-10 20:07:37.624875+05:30	2026-12-10 20:07:37.624875+05:30
155	132	10	10	20	f	2026-12-10 20:07:37.624875+05:30	2026-12-10 20:07:37.624875+05:30
156	132	11	11	20	f	2026-12-10 20:07:37.624875+05:30	2026-12-10 20:07:37.624875+05:30
157	133	12	12	40	f	2026-12-10 20:07:37.626874+05:30	2026-12-10 20:07:37.626874+05:30
158	133	13	13	30	f	2026-12-10 20:07:37.626874+05:30	2026-12-10 20:07:37.626874+05:30
159	133	14	14	30	f	2026-12-10 20:07:37.626874+05:30	2026-12-10 20:07:37.626874+05:30
160	134	15	15	50	f	2026-12-10 20:07:37.629875+05:30	2026-12-10 20:07:37.629875+05:30
161	134	16	16	25	f	2026-12-10 20:07:37.629875+05:30	2026-12-10 20:07:37.629875+05:30
162	134	17	17	25	f	2026-12-10 20:07:37.629875+05:30	2026-12-10 20:07:37.629875+05:30
163	137	22	22	30	f	2026-12-10 20:07:37.633937+05:30	2026-12-10 20:07:37.633937+05:30
164	137	23	23	20	f	2026-12-10 20:07:37.633937+05:30	2026-12-10 20:07:37.633937+05:30
165	137	24	24	30	f	2026-12-10 20:07:37.633937+05:30	2026-12-10 20:07:37.633937+05:30
166	137	25	25	20	f	2026-12-10 20:07:37.633937+05:30	2026-12-10 20:07:37.633937+05:30
167	141	18	18	35	f	2026-12-10 20:07:37.638952+05:30	2026-12-10 20:07:37.638952+05:30
168	141	19	19	25	f	2026-12-10 20:07:37.638952+05:30	2026-12-10 20:07:37.638952+05:30
169	141	20	20	20	f	2026-12-10 20:07:37.638952+05:30	2026-12-10 20:07:37.638952+05:30
170	141	21	21	20	f	2026-12-10 20:07:37.638952+05:30	2026-12-10 20:07:37.638952+05:30
171	142	29	27	30	f	2026-12-10 20:07:37.641951+05:30	2026-12-10 20:07:37.641951+05:30
172	142	26	26	60	f	2026-12-10 20:07:37.641951+05:30	2026-12-10 20:07:37.641951+05:30
173	143	28	31	70	f	2026-12-10 20:07:37.64417+05:30	2026-12-10 20:07:37.64417+05:30
174	144	27	30	70	f	2026-12-10 20:07:37.646182+05:30	2026-12-10 20:07:37.646182+05:30
175	145	26	28	70	f	2026-12-10 20:07:37.647182+05:30	2026-12-10 20:07:37.647182+05:30
176	146	29	32	60	f	2026-12-10 20:07:37.649184+05:30	2026-12-10 20:07:37.649184+05:30
177	147	26	29	60	f	2026-12-10 20:07:37.651705+05:30	2026-12-10 20:07:37.651705+05:30
178	151	30	33	60	f	2026-12-10 20:07:37.656866+05:30	2026-12-10 20:07:37.656866+05:30
179	152	31	37	60	f	2026-12-10 20:07:37.658867+05:30	2026-12-10 20:07:37.658867+05:30
180	153	32	38	60	f	2026-12-10 20:07:37.660867+05:30	2026-12-10 20:07:37.660867+05:30
181	154	30	34	60	f	2026-12-10 20:07:37.662867+05:30	2026-12-10 20:07:37.662867+05:30
182	155	30	35	60	f	2026-12-10 20:07:37.664866+05:30	2026-12-10 20:07:37.664866+05:30
183	157	33	39	60	f	2026-12-10 20:07:37.667914+05:30	2026-12-10 20:07:37.667914+05:30
184	163	5	5	40	f	2026-12-10 20:07:37.678094+05:30	2026-12-10 20:07:37.678094+05:30
185	166	15	15	50	f	2026-12-10 20:07:37.681516+05:30	2026-12-10 20:07:37.681516+05:30
186	174	26	26	60	f	2026-12-10 20:07:37.690567+05:30	2026-12-10 20:07:37.690567+05:30
187	176	27	30	70	f	2026-12-10 20:07:37.693566+05:30	2026-12-10 20:07:37.693566+05:30
188	177	26	28	70	f	2026-12-10 20:07:37.695567+05:30	2026-12-10 20:07:37.695567+05:30
189	179	26	29	60	f	2026-12-10 20:07:37.698236+05:30	2026-12-10 20:07:37.698236+05:30
190	183	30	33	60	f	2026-12-10 20:07:37.702407+05:30	2026-12-10 20:07:37.702407+05:30
191	184	31	37	60	f	2026-12-10 20:07:37.704008+05:30	2026-12-10 20:07:37.704008+05:30
192	186	30	34	60	f	2026-12-10 20:07:37.706024+05:30	2026-12-10 20:07:37.706024+05:30
193	187	30	35	60	f	2026-12-10 20:07:37.707631+05:30	2026-12-10 20:07:37.707631+05:30
194	188	30	36	60	f	2026-12-10 20:07:37.710052+05:30	2026-12-10 20:07:37.710052+05:30
195	189	33	39	60	f	2026-12-10 20:07:37.712049+05:30	2026-12-10 20:07:37.712049+05:30
196	194	3	3	20	f	2026-12-10 20:07:37.723157+05:30	2026-12-10 20:07:37.723157+05:30
197	194	4	4	20	f	2026-12-10 20:07:37.723157+05:30	2026-12-10 20:07:37.723157+05:30
198	194	2	2	25	f	2026-12-10 20:07:37.723157+05:30	2026-12-10 20:07:37.723157+05:30
199	194	1	1	35	f	2026-12-10 20:07:37.723157+05:30	2026-12-10 20:07:37.723157+05:30
200	195	6	6	30	f	2026-12-10 20:07:37.726078+05:30	2026-12-10 20:07:37.726078+05:30
201	195	5	5	40	f	2026-12-10 20:07:37.726078+05:30	2026-12-10 20:07:37.726078+05:30
202	195	7	7	30	f	2026-12-10 20:07:37.726078+05:30	2026-12-10 20:07:37.726078+05:30
203	196	8	8	35	f	2026-12-10 20:07:37.728375+05:30	2026-12-10 20:07:37.728375+05:30
204	196	9	9	25	f	2026-12-10 20:07:37.728375+05:30	2026-12-10 20:07:37.728375+05:30
205	196	10	10	20	f	2026-12-10 20:07:37.728375+05:30	2026-12-10 20:07:37.728375+05:30
206	196	11	11	20	f	2026-12-10 20:07:37.728375+05:30	2026-12-10 20:07:37.728375+05:30
207	197	12	12	40	f	2026-12-10 20:07:37.731847+05:30	2026-12-10 20:07:37.731847+05:30
208	197	13	13	30	f	2026-12-10 20:07:37.731847+05:30	2026-12-10 20:07:37.731847+05:30
209	197	14	14	30	f	2026-12-10 20:07:37.731847+05:30	2026-12-10 20:07:37.731847+05:30
210	198	15	15	50	f	2026-12-10 20:07:37.733832+05:30	2026-12-10 20:07:37.733832+05:30
211	198	16	16	25	f	2026-12-10 20:07:37.733832+05:30	2026-12-10 20:07:37.733832+05:30
212	198	17	17	25	f	2026-12-10 20:07:37.733832+05:30	2026-12-10 20:07:37.733832+05:30
213	201	22	22	30	f	2026-12-10 20:07:37.738258+05:30	2026-12-10 20:07:37.738258+05:30
214	201	23	23	20	f	2026-12-10 20:07:37.738258+05:30	2026-12-10 20:07:37.738258+05:30
215	201	24	24	30	f	2026-12-10 20:07:37.738258+05:30	2026-12-10 20:07:37.738258+05:30
216	201	25	25	20	f	2026-12-10 20:07:37.738258+05:30	2026-12-10 20:07:37.738258+05:30
217	205	18	18	35	f	2026-12-10 20:07:37.743971+05:30	2026-12-10 20:07:37.743971+05:30
218	205	19	19	25	f	2026-12-10 20:07:37.743971+05:30	2026-12-10 20:07:37.743971+05:30
219	205	20	20	20	f	2026-12-10 20:07:37.743971+05:30	2026-12-10 20:07:37.743971+05:30
220	205	21	21	20	f	2026-12-10 20:07:37.743971+05:30	2026-12-10 20:07:37.743971+05:30
221	206	29	27	30	f	2026-12-10 20:07:37.745983+05:30	2026-12-10 20:07:37.745983+05:30
222	206	26	26	60	f	2026-12-10 20:07:37.745983+05:30	2026-12-10 20:07:37.745983+05:30
223	207	28	31	70	f	2026-12-10 20:07:37.74853+05:30	2026-12-10 20:07:37.74853+05:30
224	208	27	30	70	f	2026-12-10 20:07:37.749157+05:30	2026-12-10 20:07:37.749157+05:30
225	209	26	28	70	f	2026-12-10 20:07:37.752296+05:30	2026-12-10 20:07:37.752296+05:30
226	210	29	32	60	f	2026-12-10 20:07:37.753677+05:30	2026-12-10 20:07:37.753677+05:30
227	215	30	33	60	f	2026-12-10 20:07:37.759633+05:30	2026-12-10 20:07:37.759633+05:30
228	216	31	37	60	f	2026-12-10 20:07:37.761645+05:30	2026-12-10 20:07:37.761645+05:30
229	217	32	38	60	f	2026-12-10 20:07:37.763643+05:30	2026-12-10 20:07:37.763643+05:30
230	218	30	34	60	f	2026-12-10 20:07:37.765643+05:30	2026-12-10 20:07:37.765643+05:30
231	219	30	35	60	f	2026-12-10 20:07:37.767154+05:30	2026-12-10 20:07:37.767154+05:30
232	220	30	36	60	f	2026-12-10 20:07:37.768607+05:30	2026-12-10 20:07:37.768607+05:30
233	226	3	3	20	f	2026-12-10 20:07:37.781583+05:30	2026-12-10 20:07:37.781583+05:30
234	226	4	4	20	f	2026-12-10 20:07:37.781583+05:30	2026-12-10 20:07:37.781583+05:30
235	226	2	2	25	f	2026-12-10 20:07:37.781583+05:30	2026-12-10 20:07:37.781583+05:30
236	226	1	1	35	f	2026-12-10 20:07:37.781583+05:30	2026-12-10 20:07:37.781583+05:30
237	227	6	6	30	f	2026-12-10 20:07:37.784016+05:30	2026-12-10 20:07:37.784016+05:30
238	227	5	5	40	f	2026-12-10 20:07:37.784016+05:30	2026-12-10 20:07:37.784016+05:30
239	227	7	7	30	f	2026-12-10 20:07:37.784016+05:30	2026-12-10 20:07:37.784016+05:30
240	228	8	8	35	f	2026-12-10 20:07:37.785536+05:30	2026-12-10 20:07:37.785536+05:30
241	228	9	9	25	f	2026-12-10 20:07:37.785536+05:30	2026-12-10 20:07:37.785536+05:30
242	228	10	10	20	f	2026-12-10 20:07:37.785536+05:30	2026-12-10 20:07:37.785536+05:30
243	228	11	11	20	f	2026-12-10 20:07:37.785536+05:30	2026-12-10 20:07:37.785536+05:30
244	229	12	12	40	f	2026-12-10 20:07:37.788641+05:30	2026-12-10 20:07:37.788641+05:30
245	229	13	13	30	f	2026-12-10 20:07:37.788641+05:30	2026-12-10 20:07:37.788641+05:30
246	229	14	14	30	f	2026-12-10 20:07:37.788641+05:30	2026-12-10 20:07:37.788641+05:30
247	233	22	22	30	f	2026-12-10 20:07:37.793936+05:30	2026-12-10 20:07:37.793936+05:30
248	233	23	23	20	f	2026-12-10 20:07:37.793936+05:30	2026-12-10 20:07:37.793936+05:30
249	233	24	24	30	f	2026-12-10 20:07:37.793936+05:30	2026-12-10 20:07:37.793936+05:30
250	233	25	25	20	f	2026-12-10 20:07:37.793936+05:30	2026-12-10 20:07:37.793936+05:30
251	237	18	18	35	f	2026-12-10 20:07:37.799369+05:30	2026-12-10 20:07:37.799369+05:30
252	237	19	19	25	f	2026-12-10 20:07:37.799369+05:30	2026-12-10 20:07:37.799369+05:30
253	237	20	20	20	f	2026-12-10 20:07:37.799369+05:30	2026-12-10 20:07:37.799369+05:30
254	237	21	21	20	f	2026-12-10 20:07:37.799369+05:30	2026-12-10 20:07:37.799369+05:30
255	238	29	27	30	f	2026-12-10 20:07:37.802407+05:30	2026-12-10 20:07:37.802407+05:30
256	238	26	26	60	f	2026-12-10 20:07:37.802407+05:30	2026-12-10 20:07:37.802407+05:30
257	239	28	31	70	f	2026-12-10 20:07:37.804499+05:30	2026-12-10 20:07:37.804499+05:30
258	241	26	28	70	f	2026-12-10 20:07:37.806868+05:30	2026-12-10 20:07:37.806868+05:30
259	242	29	32	60	f	2026-12-10 20:07:37.80916+05:30	2026-12-10 20:07:37.80916+05:30
260	243	26	29	60	f	2026-12-10 20:07:37.811291+05:30	2026-12-10 20:07:37.811291+05:30
261	244	27	49	40	f	2026-12-10 20:07:37.812323+05:30	2026-12-10 20:07:37.812323+05:30
262	248	31	37	60	f	2026-12-10 20:07:37.817372+05:30	2026-12-10 20:07:37.817372+05:30
263	249	32	38	60	f	2026-12-10 20:07:37.819097+05:30	2026-12-10 20:07:37.819097+05:30
264	250	30	34	60	f	2026-12-10 20:07:37.821615+05:30	2026-12-10 20:07:37.821615+05:30
265	251	30	35	60	f	2026-12-10 20:07:37.822866+05:30	2026-12-10 20:07:37.822866+05:30
266	252	30	36	60	f	2026-12-10 20:07:37.824865+05:30	2026-12-10 20:07:37.824865+05:30
267	253	33	39	60	f	2026-12-10 20:07:37.826865+05:30	2026-12-10 20:07:37.826865+05:30
268	258	3	3	20	f	2026-12-10 20:07:37.838048+05:30	2026-12-10 20:07:37.838048+05:30
269	258	4	4	20	f	2026-12-10 20:07:37.838048+05:30	2026-12-10 20:07:37.838048+05:30
270	258	2	2	25	f	2026-12-10 20:07:37.838048+05:30	2026-12-10 20:07:37.838048+05:30
271	258	1	1	35	f	2026-12-10 20:07:37.838048+05:30	2026-12-10 20:07:37.838048+05:30
272	260	8	8	35	f	2026-12-10 20:07:37.842123+05:30	2026-12-10 20:07:37.842123+05:30
273	260	9	9	25	f	2026-12-10 20:07:37.842123+05:30	2026-12-10 20:07:37.842123+05:30
274	260	10	10	20	f	2026-12-10 20:07:37.842123+05:30	2026-12-10 20:07:37.842123+05:30
275	260	11	11	20	f	2026-12-10 20:07:37.842123+05:30	2026-12-10 20:07:37.842123+05:30
276	261	12	12	40	f	2026-12-10 20:07:37.843661+05:30	2026-12-10 20:07:37.843661+05:30
277	261	13	13	30	f	2026-12-10 20:07:37.843661+05:30	2026-12-10 20:07:37.843661+05:30
278	261	14	14	30	f	2026-12-10 20:07:37.843661+05:30	2026-12-10 20:07:37.843661+05:30
279	262	15	15	50	f	2026-12-10 20:07:37.846661+05:30	2026-12-10 20:07:37.846661+05:30
280	262	16	16	25	f	2026-12-10 20:07:37.846661+05:30	2026-12-10 20:07:37.846661+05:30
281	262	17	17	25	f	2026-12-10 20:07:37.846661+05:30	2026-12-10 20:07:37.846661+05:30
282	263	7	44	40	f	2026-12-10 20:07:37.848663+05:30	2026-12-10 20:07:37.848663+05:30
283	264	5	45	40	f	2026-12-10 20:07:37.850666+05:30	2026-12-10 20:07:37.850666+05:30
284	265	22	22	30	f	2026-12-10 20:07:37.852862+05:30	2026-12-10 20:07:37.852862+05:30
285	265	23	23	20	f	2026-12-10 20:07:37.852862+05:30	2026-12-10 20:07:37.852862+05:30
286	265	24	24	30	f	2026-12-10 20:07:37.852862+05:30	2026-12-10 20:07:37.852862+05:30
287	265	25	25	20	f	2026-12-10 20:07:37.852862+05:30	2026-12-10 20:07:37.852862+05:30
288	269	18	18	35	f	2026-12-10 20:07:37.857877+05:30	2026-12-10 20:07:37.857877+05:30
289	269	19	19	25	f	2026-12-10 20:07:37.857877+05:30	2026-12-10 20:07:37.857877+05:30
290	269	20	20	20	f	2026-12-10 20:07:37.857877+05:30	2026-12-10 20:07:37.857877+05:30
291	269	21	21	20	f	2026-12-10 20:07:37.857877+05:30	2026-12-10 20:07:37.857877+05:30
292	271	28	31	70	f	2026-12-10 20:07:37.861002+05:30	2026-12-10 20:07:37.861002+05:30
293	272	27	30	70	f	2026-12-10 20:07:37.863166+05:30	2026-12-10 20:07:37.863166+05:30
294	273	26	28	70	f	2026-12-10 20:07:37.865194+05:30	2026-12-10 20:07:37.865194+05:30
295	274	29	32	60	f	2026-12-10 20:07:37.866992+05:30	2026-12-10 20:07:37.866992+05:30
296	275	26	29	60	f	2026-12-10 20:07:37.868664+05:30	2026-12-10 20:07:37.868664+05:30
297	279	30	33	60	f	2026-12-10 20:07:37.873246+05:30	2026-12-10 20:07:37.873246+05:30
298	281	32	38	60	f	2026-12-10 20:07:37.876255+05:30	2026-12-10 20:07:37.876255+05:30
299	282	30	34	60	f	2026-12-10 20:07:37.878375+05:30	2026-12-10 20:07:37.878375+05:30
300	283	30	35	60	f	2026-12-10 20:07:37.879673+05:30	2026-12-10 20:07:37.879673+05:30
301	284	30	36	60	f	2026-12-10 20:07:37.881985+05:30	2026-12-10 20:07:37.881985+05:30
302	285	33	39	60	f	2026-12-10 20:07:37.884061+05:30	2026-12-10 20:07:37.884061+05:30
303	286	31	40	50	f	2026-12-10 20:07:37.885631+05:30	2026-12-10 20:07:37.885631+05:30
304	290	3	3	20	f	2026-12-10 20:07:37.895836+05:30	2026-12-10 20:07:37.895836+05:30
305	290	4	4	20	f	2026-12-10 20:07:37.895836+05:30	2026-12-10 20:07:37.895836+05:30
306	290	2	2	25	f	2026-12-10 20:07:37.895836+05:30	2026-12-10 20:07:37.895836+05:30
307	290	1	1	35	f	2026-12-10 20:07:37.895836+05:30	2026-12-10 20:07:37.895836+05:30
308	291	6	6	30	f	2026-12-10 20:07:37.899368+05:30	2026-12-10 20:07:37.899368+05:30
309	291	7	7	30	f	2026-12-10 20:07:37.899368+05:30	2026-12-10 20:07:37.899368+05:30
310	291	5	5	40	f	2026-12-10 20:07:37.899368+05:30	2026-12-10 20:07:37.899368+05:30
311	292	8	8	35	f	2026-12-10 20:07:37.902017+05:30	2026-12-10 20:07:37.902017+05:30
312	292	9	9	25	f	2026-12-10 20:07:37.902017+05:30	2026-12-10 20:07:37.902017+05:30
313	292	10	10	20	f	2026-12-10 20:07:37.902017+05:30	2026-12-10 20:07:37.902017+05:30
314	292	11	11	20	f	2026-12-10 20:07:37.902017+05:30	2026-12-10 20:07:37.902017+05:30
315	293	12	12	40	f	2026-12-10 20:07:37.904348+05:30	2026-12-10 20:07:37.904348+05:30
316	293	13	13	30	f	2026-12-10 20:07:37.904348+05:30	2026-12-10 20:07:37.904348+05:30
317	293	14	14	30	f	2026-12-10 20:07:37.904348+05:30	2026-12-10 20:07:37.904348+05:30
318	294	15	15	50	f	2026-12-10 20:07:37.906393+05:30	2026-12-10 20:07:37.906393+05:30
319	294	16	16	25	f	2026-12-10 20:07:37.906393+05:30	2026-12-10 20:07:37.906393+05:30
320	294	17	17	25	f	2026-12-10 20:07:37.906393+05:30	2026-12-10 20:07:37.906393+05:30
321	297	22	22	30	f	2026-12-10 20:07:37.910448+05:30	2026-12-10 20:07:37.910448+05:30
322	297	23	23	20	f	2026-12-10 20:07:37.910448+05:30	2026-12-10 20:07:37.910448+05:30
323	297	24	24	30	f	2026-12-10 20:07:37.910448+05:30	2026-12-10 20:07:37.910448+05:30
324	297	25	25	20	f	2026-12-10 20:07:37.910448+05:30	2026-12-10 20:07:37.910448+05:30
325	301	18	18	35	f	2026-12-10 20:07:37.915763+05:30	2026-12-10 20:07:37.915763+05:30
326	301	19	19	25	f	2026-12-10 20:07:37.915763+05:30	2026-12-10 20:07:37.915763+05:30
327	301	20	20	20	f	2026-12-10 20:07:37.915763+05:30	2026-12-10 20:07:37.915763+05:30
328	301	21	21	20	f	2026-12-10 20:07:37.915763+05:30	2026-12-10 20:07:37.915763+05:30
329	302	29	27	30	f	2026-12-10 20:07:37.918763+05:30	2026-12-10 20:07:37.918763+05:30
330	302	26	26	60	f	2026-12-10 20:07:37.918763+05:30	2026-12-10 20:07:37.918763+05:30
331	303	28	31	70	f	2026-12-10 20:07:37.920121+05:30	2026-12-10 20:07:37.920121+05:30
332	304	27	30	70	f	2026-12-10 20:07:37.922533+05:30	2026-12-10 20:07:37.922533+05:30
333	306	29	32	60	f	2026-12-10 20:07:37.924744+05:30	2026-12-10 20:07:37.924744+05:30
334	307	26	29	60	f	2026-12-10 20:07:37.926295+05:30	2026-12-10 20:07:37.926295+05:30
335	311	30	33	60	f	2026-12-10 20:07:37.931596+05:30	2026-12-10 20:07:37.931596+05:30
336	312	31	37	60	f	2026-12-10 20:07:37.932781+05:30	2026-12-10 20:07:37.932781+05:30
337	313	32	38	60	f	2026-12-10 20:07:37.933803+05:30	2026-12-10 20:07:37.933803+05:30
338	315	30	35	60	f	2026-12-10 20:07:37.93704+05:30	2026-12-10 20:07:37.93704+05:30
339	316	30	36	60	f	2026-12-10 20:07:37.939227+05:30	2026-12-10 20:07:37.939227+05:30
340	317	33	39	60	f	2026-12-10 20:07:37.940223+05:30	2026-12-10 20:07:37.940223+05:30
341	322	3	3	20	f	2026-12-10 20:07:37.953216+05:30	2026-12-10 20:07:37.953216+05:30
342	322	4	4	20	f	2026-12-10 20:07:37.953216+05:30	2026-12-10 20:07:37.953216+05:30
343	322	2	2	25	f	2026-12-10 20:07:37.953216+05:30	2026-12-10 20:07:37.953216+05:30
344	322	1	1	35	f	2026-12-10 20:07:37.953216+05:30	2026-12-10 20:07:37.953216+05:30
345	323	5	5	40	f	2026-12-10 20:07:37.955995+05:30	2026-12-10 20:07:37.955995+05:30
346	323	6	6	30	f	2026-12-10 20:07:37.955995+05:30	2026-12-10 20:07:37.955995+05:30
347	323	7	7	30	f	2026-12-10 20:07:37.955995+05:30	2026-12-10 20:07:37.955995+05:30
348	324	8	8	35	f	2026-12-10 20:07:37.957707+05:30	2026-12-10 20:07:37.957707+05:30
349	324	9	9	25	f	2026-12-10 20:07:37.957707+05:30	2026-12-10 20:07:37.957707+05:30
350	324	10	10	20	f	2026-12-10 20:07:37.957707+05:30	2026-12-10 20:07:37.957707+05:30
351	324	11	11	20	f	2026-12-10 20:07:37.957707+05:30	2026-12-10 20:07:37.957707+05:30
352	325	12	12	40	f	2026-12-10 20:07:37.96025+05:30	2026-12-10 20:07:37.96025+05:30
353	325	13	13	30	f	2026-12-10 20:07:37.96025+05:30	2026-12-10 20:07:37.96025+05:30
354	325	14	14	30	f	2026-12-10 20:07:37.96025+05:30	2026-12-10 20:07:37.96025+05:30
355	326	15	15	50	f	2026-12-10 20:07:37.962294+05:30	2026-12-10 20:07:37.962294+05:30
356	326	16	16	25	f	2026-12-10 20:07:37.962294+05:30	2026-12-10 20:07:37.962294+05:30
357	326	17	17	25	f	2026-12-10 20:07:37.962294+05:30	2026-12-10 20:07:37.962294+05:30
358	329	22	22	30	f	2026-12-10 20:07:37.967128+05:30	2026-12-10 20:07:37.967128+05:30
359	329	23	23	20	f	2026-12-10 20:07:37.967128+05:30	2026-12-10 20:07:37.967128+05:30
360	329	24	24	30	f	2026-12-10 20:07:37.967128+05:30	2026-12-10 20:07:37.967128+05:30
361	329	25	25	20	f	2026-12-10 20:07:37.967128+05:30	2026-12-10 20:07:37.967128+05:30
362	333	18	18	35	f	2026-12-10 20:07:37.973079+05:30	2026-12-10 20:07:37.973079+05:30
363	333	19	19	25	f	2026-12-10 20:07:37.973079+05:30	2026-12-10 20:07:37.973079+05:30
364	333	20	20	20	f	2026-12-10 20:07:37.973079+05:30	2026-12-10 20:07:37.973079+05:30
365	333	21	21	20	f	2026-12-10 20:07:37.973079+05:30	2026-12-10 20:07:37.973079+05:30
366	334	29	27	30	f	2026-12-10 20:07:37.975063+05:30	2026-12-10 20:07:37.975063+05:30
367	334	26	26	60	f	2026-12-10 20:07:37.975063+05:30	2026-12-10 20:07:37.975063+05:30
368	335	28	31	70	f	2026-12-10 20:07:37.977588+05:30	2026-12-10 20:07:37.977588+05:30
369	336	27	30	70	f	2026-12-10 20:07:37.97862+05:30	2026-12-10 20:07:37.97862+05:30
370	337	26	28	70	f	2026-12-10 20:07:37.980652+05:30	2026-12-10 20:07:37.980652+05:30
371	338	29	32	60	f	2026-12-10 20:07:37.982156+05:30	2026-12-10 20:07:37.982156+05:30
372	339	26	29	60	f	2026-12-10 20:07:37.984738+05:30	2026-12-10 20:07:37.984738+05:30
373	343	30	33	60	f	2026-12-10 20:07:37.989177+05:30	2026-12-10 20:07:37.989177+05:30
374	344	31	37	60	f	2026-12-10 20:07:37.990197+05:30	2026-12-10 20:07:37.990197+05:30
375	345	32	38	60	f	2026-12-10 20:07:37.99266+05:30	2026-12-10 20:07:37.99266+05:30
376	346	30	34	60	f	2026-12-10 20:07:37.994679+05:30	2026-12-10 20:07:37.994679+05:30
377	348	30	36	60	f	2026-12-10 20:07:37.99612+05:30	2026-12-10 20:07:37.99612+05:30
378	349	33	39	60	f	2026-12-10 20:07:37.998239+05:30	2026-12-10 20:07:37.998239+05:30
379	354	2	2	25	f	2026-12-10 20:07:38.011093+05:30	2026-12-10 20:07:38.011093+05:30
380	354	4	4	20	f	2026-12-10 20:07:38.011093+05:30	2026-12-10 20:07:38.011093+05:30
381	354	1	1	35	f	2026-12-10 20:07:38.011093+05:30	2026-12-10 20:07:38.011093+05:30
382	355	6	6	30	f	2026-12-10 20:07:38.013555+05:30	2026-12-10 20:07:38.013555+05:30
383	355	5	5	40	f	2026-12-10 20:07:38.013555+05:30	2026-12-10 20:07:38.013555+05:30
384	355	7	7	30	f	2026-12-10 20:07:38.013555+05:30	2026-12-10 20:07:38.013555+05:30
385	356	8	8	35	f	2026-12-10 20:07:38.016035+05:30	2026-12-10 20:07:38.016035+05:30
386	356	9	9	25	f	2026-12-10 20:07:38.016035+05:30	2026-12-10 20:07:38.016035+05:30
387	356	10	10	20	f	2026-12-10 20:07:38.016035+05:30	2026-12-10 20:07:38.016035+05:30
388	356	11	11	20	f	2026-12-10 20:07:38.016035+05:30	2026-12-10 20:07:38.016035+05:30
389	357	12	12	40	f	2026-12-10 20:07:38.019214+05:30	2026-12-10 20:07:38.019214+05:30
390	357	13	13	30	f	2026-12-10 20:07:38.019214+05:30	2026-12-10 20:07:38.019214+05:30
391	357	14	14	30	f	2026-12-10 20:07:38.019214+05:30	2026-12-10 20:07:38.019214+05:30
392	358	15	15	50	f	2026-12-10 20:07:38.021239+05:30	2026-12-10 20:07:38.021239+05:30
393	358	16	16	25	f	2026-12-10 20:07:38.021239+05:30	2026-12-10 20:07:38.021239+05:30
394	358	17	17	25	f	2026-12-10 20:07:38.021239+05:30	2026-12-10 20:07:38.021239+05:30
395	361	22	22	30	f	2026-12-10 20:07:38.025981+05:30	2026-12-10 20:07:38.025981+05:30
396	361	23	23	20	f	2026-12-10 20:07:38.025981+05:30	2026-12-10 20:07:38.025981+05:30
397	361	24	24	30	f	2026-12-10 20:07:38.025981+05:30	2026-12-10 20:07:38.025981+05:30
398	361	25	25	20	f	2026-12-10 20:07:38.025981+05:30	2026-12-10 20:07:38.025981+05:30
399	365	18	18	35	f	2026-12-10 20:07:38.031525+05:30	2026-12-10 20:07:38.031525+05:30
400	365	19	19	25	f	2026-12-10 20:07:38.031525+05:30	2026-12-10 20:07:38.031525+05:30
401	365	20	20	20	f	2026-12-10 20:07:38.031525+05:30	2026-12-10 20:07:38.031525+05:30
402	365	21	21	20	f	2026-12-10 20:07:38.031525+05:30	2026-12-10 20:07:38.031525+05:30
403	366	29	27	30	f	2026-12-10 20:07:38.033591+05:30	2026-12-10 20:07:38.033591+05:30
404	366	26	26	60	f	2026-12-10 20:07:38.033591+05:30	2026-12-10 20:07:38.033591+05:30
405	367	28	31	70	f	2026-12-10 20:07:38.036336+05:30	2026-12-10 20:07:38.036336+05:30
406	368	27	30	70	f	2026-12-10 20:07:38.037912+05:30	2026-12-10 20:07:38.037912+05:30
407	369	26	28	70	f	2026-12-10 20:07:38.040063+05:30	2026-12-10 20:07:38.040063+05:30
408	370	29	32	60	f	2026-12-10 20:07:38.041087+05:30	2026-12-10 20:07:38.041087+05:30
409	371	26	29	60	f	2026-12-10 20:07:38.045093+05:30	2026-12-10 20:07:38.045093+05:30
410	372	31	50	30	f	2026-12-10 20:07:38.046438+05:30	2026-12-10 20:07:38.046438+05:30
411	375	30	33	60	f	2026-12-10 20:07:38.050593+05:30	2026-12-10 20:07:38.050593+05:30
412	377	32	38	60	f	2026-12-10 20:07:38.053435+05:30	2026-12-10 20:07:38.053435+05:30
413	378	30	34	60	f	2026-12-10 20:07:38.054941+05:30	2026-12-10 20:07:38.054941+05:30
414	379	30	35	60	f	2026-12-10 20:07:38.056566+05:30	2026-12-10 20:07:38.056566+05:30
415	381	33	39	60	f	2026-12-10 20:07:38.059591+05:30	2026-12-10 20:07:38.059591+05:30
416	387	5	5	40	f	2026-12-10 20:07:38.068868+05:30	2026-12-10 20:07:38.068868+05:30
417	390	15	15	50	f	2026-12-10 20:07:38.07258+05:30	2026-12-10 20:07:38.07258+05:30
418	398	26	26	60	f	2026-12-10 20:07:38.081291+05:30	2026-12-10 20:07:38.081291+05:30
419	400	27	30	70	f	2026-12-10 20:07:38.083898+05:30	2026-12-10 20:07:38.083898+05:30
420	401	26	28	70	f	2026-12-10 20:07:38.085637+05:30	2026-12-10 20:07:38.085637+05:30
421	403	26	29	60	f	2026-12-10 20:07:38.088072+05:30	2026-12-10 20:07:38.088072+05:30
422	407	30	33	60	f	2026-12-10 20:07:38.093361+05:30	2026-12-10 20:07:38.093361+05:30
423	408	31	37	60	f	2026-12-10 20:07:38.095379+05:30	2026-12-10 20:07:38.095379+05:30
424	410	30	34	60	f	2026-12-10 20:07:38.098393+05:30	2026-12-10 20:07:38.098393+05:30
425	411	30	35	60	f	2026-12-10 20:07:38.100378+05:30	2026-12-10 20:07:38.100378+05:30
426	412	30	36	60	f	2026-12-10 20:07:38.102553+05:30	2026-12-10 20:07:38.102553+05:30
427	413	33	39	60	f	2026-12-10 20:07:38.103568+05:30	2026-12-10 20:07:38.103568+05:30
428	418	3	3	20	f	2026-12-10 20:07:38.115127+05:30	2026-12-10 20:07:38.115127+05:30
429	418	4	4	20	f	2026-12-10 20:07:38.115127+05:30	2026-12-10 20:07:38.115127+05:30
430	418	2	2	25	f	2026-12-10 20:07:38.115127+05:30	2026-12-10 20:07:38.115127+05:30
431	418	1	1	35	f	2026-12-10 20:07:38.115127+05:30	2026-12-10 20:07:38.115127+05:30
432	419	6	6	30	f	2026-12-10 20:07:38.118166+05:30	2026-12-10 20:07:38.118166+05:30
433	419	5	5	40	f	2026-12-10 20:07:38.118166+05:30	2026-12-10 20:07:38.118166+05:30
434	419	7	7	30	f	2026-12-10 20:07:38.118166+05:30	2026-12-10 20:07:38.118166+05:30
435	420	8	8	35	f	2026-12-10 20:07:38.120177+05:30	2026-12-10 20:07:38.120177+05:30
436	420	9	9	25	f	2026-12-10 20:07:38.120177+05:30	2026-12-10 20:07:38.120177+05:30
437	420	10	10	20	f	2026-12-10 20:07:38.120177+05:30	2026-12-10 20:07:38.120177+05:30
438	420	11	11	20	f	2026-12-10 20:07:38.120177+05:30	2026-12-10 20:07:38.120177+05:30
439	421	12	12	40	f	2026-12-10 20:07:38.122801+05:30	2026-12-10 20:07:38.122801+05:30
440	421	13	13	30	f	2026-12-10 20:07:38.122801+05:30	2026-12-10 20:07:38.122801+05:30
441	421	14	14	30	f	2026-12-10 20:07:38.122801+05:30	2026-12-10 20:07:38.122801+05:30
442	422	15	15	50	f	2026-12-10 20:07:38.124729+05:30	2026-12-10 20:07:38.124729+05:30
443	422	16	16	25	f	2026-12-10 20:07:38.124729+05:30	2026-12-10 20:07:38.124729+05:30
444	422	17	17	25	f	2026-12-10 20:07:38.124729+05:30	2026-12-10 20:07:38.124729+05:30
445	425	22	22	30	f	2026-12-10 20:07:38.129088+05:30	2026-12-10 20:07:38.129088+05:30
446	425	23	23	20	f	2026-12-10 20:07:38.129088+05:30	2026-12-10 20:07:38.129088+05:30
447	425	24	24	30	f	2026-12-10 20:07:38.129088+05:30	2026-12-10 20:07:38.129088+05:30
448	425	25	25	20	f	2026-12-10 20:07:38.129088+05:30	2026-12-10 20:07:38.129088+05:30
449	428	26	48	30	f	2026-12-10 20:07:38.133245+05:30	2026-12-10 20:07:38.133245+05:30
450	429	18	18	35	f	2026-12-10 20:07:38.135312+05:30	2026-12-10 20:07:38.135312+05:30
451	429	19	19	25	f	2026-12-10 20:07:38.135312+05:30	2026-12-10 20:07:38.135312+05:30
452	429	20	20	20	f	2026-12-10 20:07:38.135312+05:30	2026-12-10 20:07:38.135312+05:30
453	429	21	21	20	f	2026-12-10 20:07:38.135312+05:30	2026-12-10 20:07:38.135312+05:30
454	430	26	26	60	f	2026-12-10 20:07:38.137406+05:30	2026-12-10 20:07:38.137406+05:30
455	430	29	27	30	f	2026-12-10 20:07:38.137406+05:30	2026-12-10 20:07:38.137406+05:30
456	431	28	31	70	f	2026-12-10 20:07:38.139793+05:30	2026-12-10 20:07:38.139793+05:30
457	432	27	30	70	f	2026-12-10 20:07:38.141871+05:30	2026-12-10 20:07:38.141871+05:30
458	434	29	32	60	f	2026-12-10 20:07:38.143964+05:30	2026-12-10 20:07:38.143964+05:30
459	439	30	33	60	f	2026-12-10 20:07:38.148943+05:30	2026-12-10 20:07:38.148943+05:30
460	440	31	37	60	f	2026-12-10 20:07:38.151392+05:30	2026-12-10 20:07:38.151392+05:30
461	441	32	38	60	f	2026-12-10 20:07:38.153392+05:30	2026-12-10 20:07:38.153392+05:30
462	442	30	34	60	f	2026-12-10 20:07:38.154898+05:30	2026-12-10 20:07:38.154898+05:30
463	443	30	35	60	f	2026-12-10 20:07:38.156935+05:30	2026-12-10 20:07:38.156935+05:30
464	444	30	36	60	f	2026-12-10 20:07:38.159286+05:30	2026-12-10 20:07:38.159286+05:30
465	450	3	3	20	f	2026-12-10 20:07:38.17193+05:30	2026-12-10 20:07:38.17193+05:30
466	450	4	4	20	f	2026-12-10 20:07:38.17193+05:30	2026-12-10 20:07:38.17193+05:30
467	450	2	2	25	f	2026-12-10 20:07:38.17193+05:30	2026-12-10 20:07:38.17193+05:30
468	450	1	1	35	f	2026-12-10 20:07:38.17193+05:30	2026-12-10 20:07:38.17193+05:30
469	451	6	6	30	f	2026-12-10 20:07:38.173916+05:30	2026-12-10 20:07:38.173916+05:30
470	451	5	5	40	f	2026-12-10 20:07:38.173916+05:30	2026-12-10 20:07:38.173916+05:30
471	451	7	7	30	f	2026-12-10 20:07:38.173916+05:30	2026-12-10 20:07:38.173916+05:30
472	452	8	8	35	f	2026-12-10 20:07:38.177056+05:30	2026-12-10 20:07:38.177056+05:30
473	452	9	9	25	f	2026-12-10 20:07:38.177056+05:30	2026-12-10 20:07:38.177056+05:30
474	452	10	10	20	f	2026-12-10 20:07:38.177056+05:30	2026-12-10 20:07:38.177056+05:30
475	452	11	11	20	f	2026-12-10 20:07:38.177056+05:30	2026-12-10 20:07:38.177056+05:30
476	453	12	12	40	f	2026-12-10 20:07:38.179054+05:30	2026-12-10 20:07:38.179054+05:30
477	453	13	13	30	f	2026-12-10 20:07:38.179054+05:30	2026-12-10 20:07:38.179054+05:30
478	453	14	14	30	f	2026-12-10 20:07:38.179054+05:30	2026-12-10 20:07:38.179054+05:30
479	457	22	22	30	f	2026-12-10 20:07:38.184616+05:30	2026-12-10 20:07:38.184616+05:30
480	457	23	23	20	f	2026-12-10 20:07:38.184616+05:30	2026-12-10 20:07:38.184616+05:30
481	457	24	24	30	f	2026-12-10 20:07:38.184616+05:30	2026-12-10 20:07:38.184616+05:30
482	457	25	25	20	f	2026-12-10 20:07:38.184616+05:30	2026-12-10 20:07:38.184616+05:30
483	461	18	18	35	f	2026-12-10 20:07:38.189684+05:30	2026-12-10 20:07:38.189684+05:30
484	461	19	19	25	f	2026-12-10 20:07:38.189684+05:30	2026-12-10 20:07:38.189684+05:30
485	461	20	20	20	f	2026-12-10 20:07:38.189684+05:30	2026-12-10 20:07:38.189684+05:30
486	461	21	21	20	f	2026-12-10 20:07:38.189684+05:30	2026-12-10 20:07:38.189684+05:30
487	462	29	27	30	f	2026-12-10 20:07:38.191748+05:30	2026-12-10 20:07:38.191748+05:30
488	462	26	26	60	f	2026-12-10 20:07:38.191748+05:30	2026-12-10 20:07:38.191748+05:30
489	463	28	31	70	f	2026-12-10 20:07:38.194007+05:30	2026-12-10 20:07:38.194007+05:30
490	466	29	32	60	f	2026-12-10 20:07:38.197894+05:30	2026-12-10 20:07:38.197894+05:30
491	467	26	29	60	f	2026-12-10 20:07:38.198894+05:30	2026-12-10 20:07:38.198894+05:30
492	468	27	49	40	f	2026-12-10 20:07:38.202341+05:30	2026-12-10 20:07:38.202341+05:30
493	472	31	37	60	f	2026-12-10 20:07:38.206793+05:30	2026-12-10 20:07:38.206793+05:30
494	473	32	38	60	f	2026-12-10 20:07:38.207956+05:30	2026-12-10 20:07:38.207956+05:30
495	474	30	34	60	f	2026-12-10 20:07:38.209955+05:30	2026-12-10 20:07:38.209955+05:30
496	475	30	35	60	f	2026-12-10 20:07:38.21109+05:30	2026-12-10 20:07:38.21109+05:30
497	476	30	36	60	f	2026-12-10 20:07:38.213205+05:30	2026-12-10 20:07:38.213205+05:30
498	477	33	39	60	f	2026-12-10 20:07:38.214594+05:30	2026-12-10 20:07:38.214594+05:30
499	482	3	3	20	f	2026-12-10 20:07:38.227454+05:30	2026-12-10 20:07:38.227454+05:30
500	482	4	4	20	f	2026-12-10 20:07:38.227454+05:30	2026-12-10 20:07:38.227454+05:30
501	482	2	2	25	f	2026-12-10 20:07:38.227454+05:30	2026-12-10 20:07:38.227454+05:30
502	482	1	1	35	f	2026-12-10 20:07:38.227454+05:30	2026-12-10 20:07:38.227454+05:30
503	484	8	8	35	f	2026-12-10 20:07:38.229892+05:30	2026-12-10 20:07:38.229892+05:30
504	484	9	9	25	f	2026-12-10 20:07:38.229892+05:30	2026-12-10 20:07:38.229892+05:30
505	484	10	10	20	f	2026-12-10 20:07:38.229892+05:30	2026-12-10 20:07:38.229892+05:30
506	484	11	11	20	f	2026-12-10 20:07:38.229892+05:30	2026-12-10 20:07:38.229892+05:30
507	485	12	12	40	f	2026-12-10 20:07:38.232378+05:30	2026-12-10 20:07:38.232378+05:30
508	485	13	13	30	f	2026-12-10 20:07:38.232378+05:30	2026-12-10 20:07:38.232378+05:30
509	485	14	14	30	f	2026-12-10 20:07:38.232378+05:30	2026-12-10 20:07:38.232378+05:30
510	486	15	15	50	f	2026-12-10 20:07:38.234897+05:30	2026-12-10 20:07:38.234897+05:30
511	486	16	16	25	f	2026-12-10 20:07:38.234897+05:30	2026-12-10 20:07:38.234897+05:30
512	486	17	17	25	f	2026-12-10 20:07:38.234897+05:30	2026-12-10 20:07:38.234897+05:30
513	487	7	44	40	f	2026-12-10 20:07:38.235896+05:30	2026-12-10 20:07:38.235896+05:30
514	488	5	45	40	f	2026-12-10 20:07:38.238051+05:30	2026-12-10 20:07:38.238051+05:30
515	489	22	22	30	f	2026-12-10 20:07:38.24106+05:30	2026-12-10 20:07:38.24106+05:30
516	489	23	23	20	f	2026-12-10 20:07:38.24106+05:30	2026-12-10 20:07:38.24106+05:30
517	489	24	24	30	f	2026-12-10 20:07:38.24106+05:30	2026-12-10 20:07:38.24106+05:30
518	489	25	25	20	f	2026-12-10 20:07:38.24106+05:30	2026-12-10 20:07:38.24106+05:30
519	493	18	18	35	f	2026-12-10 20:07:38.24606+05:30	2026-12-10 20:07:38.24606+05:30
520	493	19	19	25	f	2026-12-10 20:07:38.24606+05:30	2026-12-10 20:07:38.24606+05:30
521	493	20	20	20	f	2026-12-10 20:07:38.24606+05:30	2026-12-10 20:07:38.24606+05:30
522	493	21	21	20	f	2026-12-10 20:07:38.24606+05:30	2026-12-10 20:07:38.24606+05:30
523	495	28	31	70	f	2026-12-10 20:07:38.249583+05:30	2026-12-10 20:07:38.249583+05:30
524	496	27	30	70	f	2026-12-10 20:07:38.251088+05:30	2026-12-10 20:07:38.251088+05:30
525	497	26	28	70	f	2026-12-10 20:07:38.253099+05:30	2026-12-10 20:07:38.253099+05:30
526	499	26	29	60	f	2026-12-10 20:07:38.256054+05:30	2026-12-10 20:07:38.256054+05:30
527	503	30	33	60	f	2026-12-10 20:07:38.260067+05:30	2026-12-10 20:07:38.260067+05:30
528	505	32	38	60	f	2026-12-10 20:07:38.262598+05:30	2026-12-10 20:07:38.262598+05:30
529	506	30	34	60	f	2026-12-10 20:07:38.264105+05:30	2026-12-10 20:07:38.264105+05:30
530	507	30	35	60	f	2026-12-10 20:07:38.265477+05:30	2026-12-10 20:07:38.265477+05:30
531	508	30	36	60	f	2026-12-10 20:07:38.266999+05:30	2026-12-10 20:07:38.266999+05:30
532	509	33	39	60	f	2026-12-10 20:07:38.269565+05:30	2026-12-10 20:07:38.269565+05:30
533	510	31	40	50	f	2026-12-10 20:07:38.27082+05:30	2026-12-10 20:07:38.27082+05:30
534	514	3	3	20	f	2026-12-10 20:07:38.281591+05:30	2026-12-10 20:07:38.281591+05:30
535	514	4	4	20	f	2026-12-10 20:07:38.281591+05:30	2026-12-10 20:07:38.281591+05:30
536	514	2	2	25	f	2026-12-10 20:07:38.281591+05:30	2026-12-10 20:07:38.281591+05:30
537	514	1	1	35	f	2026-12-10 20:07:38.281591+05:30	2026-12-10 20:07:38.281591+05:30
538	515	6	6	30	f	2026-12-10 20:07:38.28361+05:30	2026-12-10 20:07:38.28361+05:30
539	515	7	7	30	f	2026-12-10 20:07:38.28361+05:30	2026-12-10 20:07:38.28361+05:30
540	515	5	5	40	f	2026-12-10 20:07:38.28361+05:30	2026-12-10 20:07:38.28361+05:30
541	516	8	8	35	f	2026-12-10 20:07:38.288008+05:30	2026-12-10 20:07:38.288008+05:30
542	516	9	9	25	f	2026-12-10 20:07:38.288008+05:30	2026-12-10 20:07:38.288008+05:30
543	516	10	10	20	f	2026-12-10 20:07:38.288008+05:30	2026-12-10 20:07:38.288008+05:30
544	516	11	11	20	f	2026-12-10 20:07:38.288008+05:30	2026-12-10 20:07:38.288008+05:30
545	517	12	12	40	f	2026-12-10 20:07:38.290504+05:30	2026-12-10 20:07:38.290504+05:30
546	517	13	13	30	f	2026-12-10 20:07:38.290504+05:30	2026-12-10 20:07:38.290504+05:30
547	517	14	14	30	f	2026-12-10 20:07:38.290504+05:30	2026-12-10 20:07:38.290504+05:30
548	518	15	15	50	f	2026-12-10 20:07:38.292571+05:30	2026-12-10 20:07:38.292571+05:30
549	518	16	16	25	f	2026-12-10 20:07:38.292571+05:30	2026-12-10 20:07:38.292571+05:30
550	518	17	17	25	f	2026-12-10 20:07:38.292571+05:30	2026-12-10 20:07:38.292571+05:30
551	521	22	22	30	f	2026-12-10 20:07:38.296725+05:30	2026-12-10 20:07:38.296725+05:30
552	521	23	23	20	f	2026-12-10 20:07:38.296725+05:30	2026-12-10 20:07:38.296725+05:30
553	521	24	24	30	f	2026-12-10 20:07:38.296725+05:30	2026-12-10 20:07:38.296725+05:30
554	521	25	25	20	f	2026-12-10 20:07:38.296725+05:30	2026-12-10 20:07:38.296725+05:30
555	525	18	18	35	f	2026-12-10 20:07:38.302277+05:30	2026-12-10 20:07:38.302277+05:30
556	525	19	19	25	f	2026-12-10 20:07:38.302277+05:30	2026-12-10 20:07:38.302277+05:30
557	525	20	20	20	f	2026-12-10 20:07:38.302277+05:30	2026-12-10 20:07:38.302277+05:30
558	525	21	21	20	f	2026-12-10 20:07:38.302277+05:30	2026-12-10 20:07:38.302277+05:30
559	526	29	27	30	f	2026-12-10 20:07:38.304888+05:30	2026-12-10 20:07:38.304888+05:30
560	526	26	26	60	f	2026-12-10 20:07:38.304888+05:30	2026-12-10 20:07:38.304888+05:30
561	527	28	31	70	f	2026-12-10 20:07:38.30599+05:30	2026-12-10 20:07:38.30599+05:30
562	528	27	30	70	f	2026-12-10 20:07:38.308022+05:30	2026-12-10 20:07:38.308022+05:30
563	530	29	32	60	f	2026-12-10 20:07:38.31135+05:30	2026-12-10 20:07:38.31135+05:30
564	531	26	29	60	f	2026-12-10 20:07:38.313469+05:30	2026-12-10 20:07:38.313469+05:30
565	535	30	33	60	f	2026-12-10 20:07:38.317934+05:30	2026-12-10 20:07:38.317934+05:30
566	536	31	37	60	f	2026-12-10 20:07:38.319082+05:30	2026-12-10 20:07:38.319082+05:30
567	537	32	38	60	f	2026-12-10 20:07:38.321573+05:30	2026-12-10 20:07:38.321573+05:30
568	539	30	35	60	f	2026-12-10 20:07:38.323922+05:30	2026-12-10 20:07:38.323922+05:30
569	540	30	36	60	f	2026-12-10 20:07:38.326182+05:30	2026-12-10 20:07:38.326182+05:30
570	541	33	39	60	f	2026-12-10 20:07:38.327176+05:30	2026-12-10 20:07:38.327176+05:30
571	546	3	3	20	f	2026-12-10 20:07:38.342126+05:30	2026-12-10 20:07:38.342126+05:30
572	546	4	4	20	f	2026-12-10 20:07:38.342126+05:30	2026-12-10 20:07:38.342126+05:30
573	546	2	2	25	f	2026-12-10 20:07:38.342126+05:30	2026-12-10 20:07:38.342126+05:30
574	546	1	1	35	f	2026-12-10 20:07:38.342126+05:30	2026-12-10 20:07:38.342126+05:30
575	547	5	5	40	f	2026-12-10 20:07:38.34477+05:30	2026-12-10 20:07:38.34477+05:30
576	547	6	6	30	f	2026-12-10 20:07:38.34477+05:30	2026-12-10 20:07:38.34477+05:30
577	547	7	7	30	f	2026-12-10 20:07:38.34477+05:30	2026-12-10 20:07:38.34477+05:30
578	548	8	8	35	f	2026-12-10 20:07:38.347255+05:30	2026-12-10 20:07:38.347255+05:30
579	548	9	9	25	f	2026-12-10 20:07:38.347255+05:30	2026-12-10 20:07:38.347255+05:30
580	548	10	10	20	f	2026-12-10 20:07:38.347255+05:30	2026-12-10 20:07:38.347255+05:30
581	548	11	11	20	f	2026-12-10 20:07:38.347255+05:30	2026-12-10 20:07:38.347255+05:30
582	549	12	12	40	f	2026-12-10 20:07:38.348751+05:30	2026-12-10 20:07:38.348751+05:30
583	549	13	13	30	f	2026-12-10 20:07:38.348751+05:30	2026-12-10 20:07:38.348751+05:30
584	549	14	14	30	f	2026-12-10 20:07:38.348751+05:30	2026-12-10 20:07:38.348751+05:30
585	550	15	15	50	f	2026-12-10 20:07:38.351348+05:30	2026-12-10 20:07:38.351348+05:30
586	550	16	16	25	f	2026-12-10 20:07:38.351348+05:30	2026-12-10 20:07:38.351348+05:30
587	550	17	17	25	f	2026-12-10 20:07:38.351348+05:30	2026-12-10 20:07:38.351348+05:30
588	553	22	22	30	f	2026-12-10 20:07:38.355312+05:30	2026-12-10 20:07:38.355312+05:30
589	553	23	23	20	f	2026-12-10 20:07:38.355312+05:30	2026-12-10 20:07:38.355312+05:30
590	553	24	24	30	f	2026-12-10 20:07:38.355312+05:30	2026-12-10 20:07:38.355312+05:30
591	553	25	25	20	f	2026-12-10 20:07:38.355312+05:30	2026-12-10 20:07:38.355312+05:30
592	557	18	18	35	f	2026-12-10 20:07:38.361762+05:30	2026-12-10 20:07:38.361762+05:30
593	557	19	19	25	f	2026-12-10 20:07:38.361762+05:30	2026-12-10 20:07:38.361762+05:30
594	557	20	20	20	f	2026-12-10 20:07:38.361762+05:30	2026-12-10 20:07:38.361762+05:30
595	557	21	21	20	f	2026-12-10 20:07:38.361762+05:30	2026-12-10 20:07:38.361762+05:30
596	558	29	27	30	f	2026-12-10 20:07:38.36428+05:30	2026-12-10 20:07:38.36428+05:30
597	558	26	26	60	f	2026-12-10 20:07:38.36428+05:30	2026-12-10 20:07:38.36428+05:30
598	559	28	31	70	f	2026-12-10 20:07:38.365596+05:30	2026-12-10 20:07:38.365596+05:30
599	560	27	30	70	f	2026-12-10 20:07:38.368126+05:30	2026-12-10 20:07:38.368126+05:30
600	561	26	28	70	f	2026-12-10 20:07:38.369518+05:30	2026-12-10 20:07:38.369518+05:30
601	562	29	32	60	f	2026-12-10 20:07:38.371518+05:30	2026-12-10 20:07:38.371518+05:30
602	563	26	29	60	f	2026-12-10 20:07:38.373041+05:30	2026-12-10 20:07:38.373041+05:30
603	567	30	33	60	f	2026-12-10 20:07:38.377981+05:30	2026-12-10 20:07:38.377981+05:30
604	568	31	37	60	f	2026-12-10 20:07:38.380157+05:30	2026-12-10 20:07:38.380157+05:30
605	569	32	38	60	f	2026-12-10 20:07:38.381413+05:30	2026-12-10 20:07:38.381413+05:30
606	570	30	34	60	f	2026-12-10 20:07:38.383655+05:30	2026-12-10 20:07:38.383655+05:30
607	572	30	36	60	f	2026-12-10 20:07:38.386172+05:30	2026-12-10 20:07:38.386172+05:30
608	573	33	39	60	f	2026-12-10 20:07:38.387173+05:30	2026-12-10 20:07:38.387173+05:30
609	578	2	2	25	f	2026-12-10 20:07:38.399189+05:30	2026-12-10 20:07:38.399189+05:30
610	578	4	4	20	f	2026-12-10 20:07:38.399189+05:30	2026-12-10 20:07:38.399189+05:30
611	578	1	1	35	f	2026-12-10 20:07:38.399189+05:30	2026-12-10 20:07:38.399189+05:30
612	579	6	6	30	f	2026-12-10 20:07:38.400692+05:30	2026-12-10 20:07:38.400692+05:30
613	579	5	5	40	f	2026-12-10 20:07:38.400692+05:30	2026-12-10 20:07:38.400692+05:30
614	579	7	7	30	f	2026-12-10 20:07:38.400692+05:30	2026-12-10 20:07:38.400692+05:30
615	580	8	8	35	f	2026-12-10 20:07:38.403421+05:30	2026-12-10 20:07:38.403421+05:30
616	580	9	9	25	f	2026-12-10 20:07:38.403421+05:30	2026-12-10 20:07:38.403421+05:30
617	580	10	10	20	f	2026-12-10 20:07:38.403421+05:30	2026-12-10 20:07:38.403421+05:30
618	580	11	11	20	f	2026-12-10 20:07:38.403421+05:30	2026-12-10 20:07:38.403421+05:30
619	581	12	12	40	f	2026-12-10 20:07:38.406162+05:30	2026-12-10 20:07:38.406162+05:30
620	581	13	13	30	f	2026-12-10 20:07:38.406162+05:30	2026-12-10 20:07:38.406162+05:30
621	581	14	14	30	f	2026-12-10 20:07:38.406162+05:30	2026-12-10 20:07:38.406162+05:30
622	582	15	15	50	f	2026-12-10 20:07:38.408484+05:30	2026-12-10 20:07:38.408484+05:30
623	582	16	16	25	f	2026-12-10 20:07:38.408484+05:30	2026-12-10 20:07:38.408484+05:30
624	582	17	17	25	f	2026-12-10 20:07:38.408484+05:30	2026-12-10 20:07:38.408484+05:30
625	585	22	22	30	f	2026-12-10 20:07:38.412895+05:30	2026-12-10 20:07:38.412895+05:30
626	585	23	23	20	f	2026-12-10 20:07:38.412895+05:30	2026-12-10 20:07:38.412895+05:30
627	585	24	24	30	f	2026-12-10 20:07:38.412895+05:30	2026-12-10 20:07:38.412895+05:30
628	585	25	25	20	f	2026-12-10 20:07:38.412895+05:30	2026-12-10 20:07:38.412895+05:30
629	589	18	18	35	f	2026-12-10 20:07:38.418048+05:30	2026-12-10 20:07:38.418048+05:30
630	589	19	19	25	f	2026-12-10 20:07:38.418048+05:30	2026-12-10 20:07:38.418048+05:30
631	589	20	20	20	f	2026-12-10 20:07:38.418048+05:30	2026-12-10 20:07:38.418048+05:30
632	589	21	21	20	f	2026-12-10 20:07:38.418048+05:30	2026-12-10 20:07:38.418048+05:30
633	590	29	27	30	f	2026-12-10 20:07:38.420602+05:30	2026-12-10 20:07:38.420602+05:30
634	590	26	26	60	f	2026-12-10 20:07:38.420602+05:30	2026-12-10 20:07:38.420602+05:30
635	591	28	31	70	f	2026-12-10 20:07:38.422709+05:30	2026-12-10 20:07:38.422709+05:30
636	592	27	30	70	f	2026-12-10 20:07:38.423723+05:30	2026-12-10 20:07:38.423723+05:30
637	593	26	28	70	f	2026-12-10 20:07:38.426095+05:30	2026-12-10 20:07:38.426095+05:30
638	594	29	32	60	f	2026-12-10 20:07:38.428121+05:30	2026-12-10 20:07:38.428121+05:30
639	595	26	29	60	f	2026-12-10 20:07:38.429124+05:30	2026-12-10 20:07:38.429124+05:30
640	599	30	33	60	f	2026-12-10 20:07:38.433737+05:30	2026-12-10 20:07:38.433737+05:30
641	600	31	37	60	f	2026-12-10 20:07:38.436345+05:30	2026-12-10 20:07:38.436345+05:30
642	601	32	38	60	f	2026-12-10 20:07:38.437379+05:30	2026-12-10 20:07:38.437379+05:30
643	602	30	34	60	f	2026-12-10 20:07:38.439571+05:30	2026-12-10 20:07:38.439571+05:30
644	603	30	35	60	f	2026-12-10 20:07:38.441672+05:30	2026-12-10 20:07:38.441672+05:30
645	605	33	39	60	f	2026-12-10 20:07:38.444134+05:30	2026-12-10 20:07:38.444134+05:30
646	611	5	5	40	f	2026-12-10 20:07:38.453901+05:30	2026-12-10 20:07:38.453901+05:30
647	614	15	15	50	f	2026-12-10 20:07:38.457485+05:30	2026-12-10 20:07:38.457485+05:30
648	622	26	26	60	f	2026-12-10 20:07:38.465509+05:30	2026-12-10 20:07:38.465509+05:30
649	624	27	30	70	f	2026-12-10 20:07:38.468806+05:30	2026-12-10 20:07:38.468806+05:30
650	625	26	28	70	f	2026-12-10 20:07:38.469963+05:30	2026-12-10 20:07:38.469963+05:30
651	627	26	29	60	f	2026-12-10 20:07:38.473242+05:30	2026-12-10 20:07:38.473242+05:30
652	631	30	33	60	f	2026-12-10 20:07:38.477492+05:30	2026-12-10 20:07:38.477492+05:30
653	632	31	37	60	f	2026-12-10 20:07:38.479057+05:30	2026-12-10 20:07:38.479057+05:30
654	634	30	34	60	f	2026-12-10 20:07:38.482078+05:30	2026-12-10 20:07:38.482078+05:30
655	635	30	35	60	f	2026-12-10 20:07:38.483598+05:30	2026-12-10 20:07:38.483598+05:30
656	636	30	36	60	f	2026-12-10 20:07:38.484869+05:30	2026-12-10 20:07:38.484869+05:30
657	637	33	39	60	f	2026-12-10 20:07:38.487296+05:30	2026-12-10 20:07:38.487296+05:30
658	642	3	3	20	f	2026-12-10 20:07:38.499193+05:30	2026-12-10 20:07:38.499193+05:30
659	642	4	4	20	f	2026-12-10 20:07:38.499193+05:30	2026-12-10 20:07:38.499193+05:30
660	642	2	2	25	f	2026-12-10 20:07:38.499193+05:30	2026-12-10 20:07:38.499193+05:30
661	642	1	1	35	f	2026-12-10 20:07:38.499193+05:30	2026-12-10 20:07:38.499193+05:30
662	643	6	6	30	f	2026-12-10 20:07:38.502355+05:30	2026-12-10 20:07:38.502355+05:30
663	643	5	5	40	f	2026-12-10 20:07:38.502355+05:30	2026-12-10 20:07:38.502355+05:30
664	643	7	7	30	f	2026-12-10 20:07:38.502355+05:30	2026-12-10 20:07:38.502355+05:30
665	644	8	8	35	f	2026-12-10 20:07:38.504694+05:30	2026-12-10 20:07:38.504694+05:30
666	644	9	9	25	f	2026-12-10 20:07:38.504694+05:30	2026-12-10 20:07:38.504694+05:30
667	644	10	10	20	f	2026-12-10 20:07:38.504694+05:30	2026-12-10 20:07:38.504694+05:30
668	644	11	11	20	f	2026-12-10 20:07:38.504694+05:30	2026-12-10 20:07:38.504694+05:30
669	645	12	12	40	f	2026-12-10 20:07:38.507669+05:30	2026-12-10 20:07:38.507669+05:30
670	645	13	13	30	f	2026-12-10 20:07:38.507669+05:30	2026-12-10 20:07:38.507669+05:30
671	645	14	14	30	f	2026-12-10 20:07:38.507669+05:30	2026-12-10 20:07:38.507669+05:30
672	646	15	15	50	f	2026-12-10 20:07:38.509787+05:30	2026-12-10 20:07:38.509787+05:30
673	646	16	16	25	f	2026-12-10 20:07:38.509787+05:30	2026-12-10 20:07:38.509787+05:30
674	646	17	17	25	f	2026-12-10 20:07:38.509787+05:30	2026-12-10 20:07:38.509787+05:30
675	649	22	22	30	f	2026-12-10 20:07:38.513812+05:30	2026-12-10 20:07:38.513812+05:30
676	649	23	23	20	f	2026-12-10 20:07:38.513812+05:30	2026-12-10 20:07:38.513812+05:30
677	649	24	24	30	f	2026-12-10 20:07:38.513812+05:30	2026-12-10 20:07:38.513812+05:30
678	649	25	25	20	f	2026-12-10 20:07:38.513812+05:30	2026-12-10 20:07:38.513812+05:30
679	653	18	18	35	f	2026-12-10 20:07:38.519535+05:30	2026-12-10 20:07:38.519535+05:30
680	653	19	19	25	f	2026-12-10 20:07:38.519535+05:30	2026-12-10 20:07:38.519535+05:30
681	653	20	20	20	f	2026-12-10 20:07:38.519535+05:30	2026-12-10 20:07:38.519535+05:30
682	653	21	21	20	f	2026-12-10 20:07:38.519535+05:30	2026-12-10 20:07:38.519535+05:30
683	654	26	26	60	f	2026-12-10 20:07:38.521161+05:30	2026-12-10 20:07:38.521161+05:30
684	654	29	27	30	f	2026-12-10 20:07:38.521161+05:30	2026-12-10 20:07:38.521161+05:30
685	655	28	31	70	f	2026-12-10 20:07:38.524162+05:30	2026-12-10 20:07:38.524162+05:30
686	656	27	30	70	f	2026-12-10 20:07:38.525303+05:30	2026-12-10 20:07:38.525303+05:30
687	657	26	28	70	f	2026-12-10 20:07:38.527319+05:30	2026-12-10 20:07:38.527319+05:30
688	658	29	32	60	f	2026-12-10 20:07:38.528304+05:30	2026-12-10 20:07:38.528304+05:30
689	663	30	33	60	f	2026-12-10 20:07:38.535095+05:30	2026-12-10 20:07:38.535095+05:30
690	664	31	37	60	f	2026-12-10 20:07:38.536457+05:30	2026-12-10 20:07:38.536457+05:30
691	665	32	38	60	f	2026-12-10 20:07:38.538458+05:30	2026-12-10 20:07:38.538458+05:30
692	666	30	34	60	f	2026-12-10 20:07:38.539715+05:30	2026-12-10 20:07:38.539715+05:30
693	667	30	35	60	f	2026-12-10 20:07:38.540896+05:30	2026-12-10 20:07:38.540896+05:30
694	668	30	36	60	f	2026-12-10 20:07:38.542908+05:30	2026-12-10 20:07:38.542908+05:30
695	674	3	3	20	f	2026-12-10 20:07:38.55434+05:30	2026-12-10 20:07:38.55434+05:30
696	674	4	4	20	f	2026-12-10 20:07:38.55434+05:30	2026-12-10 20:07:38.55434+05:30
697	674	2	2	25	f	2026-12-10 20:07:38.55434+05:30	2026-12-10 20:07:38.55434+05:30
698	674	1	1	35	f	2026-12-10 20:07:38.55434+05:30	2026-12-10 20:07:38.55434+05:30
699	675	6	6	30	f	2026-12-10 20:07:38.556354+05:30	2026-12-10 20:07:38.556354+05:30
700	675	5	5	40	f	2026-12-10 20:07:38.556354+05:30	2026-12-10 20:07:38.556354+05:30
701	675	7	7	30	f	2026-12-10 20:07:38.556354+05:30	2026-12-10 20:07:38.556354+05:30
702	676	8	8	35	f	2026-12-10 20:07:38.55852+05:30	2026-12-10 20:07:38.55852+05:30
703	676	9	9	25	f	2026-12-10 20:07:38.55852+05:30	2026-12-10 20:07:38.55852+05:30
704	676	10	10	20	f	2026-12-10 20:07:38.55852+05:30	2026-12-10 20:07:38.55852+05:30
705	676	11	11	20	f	2026-12-10 20:07:38.55852+05:30	2026-12-10 20:07:38.55852+05:30
706	677	12	12	40	f	2026-12-10 20:07:38.561677+05:30	2026-12-10 20:07:38.561677+05:30
707	677	13	13	30	f	2026-12-10 20:07:38.561677+05:30	2026-12-10 20:07:38.561677+05:30
708	677	14	14	30	f	2026-12-10 20:07:38.561677+05:30	2026-12-10 20:07:38.561677+05:30
709	681	22	22	30	f	2026-12-10 20:07:38.566023+05:30	2026-12-10 20:07:38.566023+05:30
710	681	23	23	20	f	2026-12-10 20:07:38.566023+05:30	2026-12-10 20:07:38.566023+05:30
711	681	24	24	30	f	2026-12-10 20:07:38.566023+05:30	2026-12-10 20:07:38.566023+05:30
712	681	25	25	20	f	2026-12-10 20:07:38.566023+05:30	2026-12-10 20:07:38.566023+05:30
713	685	18	18	35	f	2026-12-10 20:07:38.56982+05:30	2026-12-10 20:07:38.56982+05:30
714	685	19	19	25	f	2026-12-10 20:07:38.56982+05:30	2026-12-10 20:07:38.56982+05:30
715	685	20	20	20	f	2026-12-10 20:07:38.56982+05:30	2026-12-10 20:07:38.56982+05:30
716	685	21	21	20	f	2026-12-10 20:07:38.56982+05:30	2026-12-10 20:07:38.56982+05:30
717	686	26	26	60	f	2026-12-10 20:07:38.572993+05:30	2026-12-10 20:07:38.572993+05:30
718	686	29	27	30	f	2026-12-10 20:07:38.572993+05:30	2026-12-10 20:07:38.572993+05:30
719	687	28	31	70	f	2026-12-10 20:07:38.575004+05:30	2026-12-10 20:07:38.575004+05:30
720	689	26	28	70	f	2026-12-10 20:07:38.576989+05:30	2026-12-10 20:07:38.576989+05:30
721	690	29	32	60	f	2026-12-10 20:07:38.579408+05:30	2026-12-10 20:07:38.579408+05:30
722	691	26	29	60	f	2026-12-10 20:07:38.58041+05:30	2026-12-10 20:07:38.58041+05:30
723	692	27	49	40	f	2026-12-10 20:07:38.58261+05:30	2026-12-10 20:07:38.58261+05:30
724	696	31	37	60	f	2026-12-10 20:07:38.587834+05:30	2026-12-10 20:07:38.587834+05:30
725	697	32	38	60	f	2026-12-10 20:07:38.589831+05:30	2026-12-10 20:07:38.589831+05:30
726	698	30	34	60	f	2026-12-10 20:07:38.591287+05:30	2026-12-10 20:07:38.591287+05:30
727	699	30	35	60	f	2026-12-10 20:07:38.593826+05:30	2026-12-10 20:07:38.593826+05:30
728	700	30	36	60	f	2026-12-10 20:07:38.595028+05:30	2026-12-10 20:07:38.595028+05:30
729	701	33	39	60	f	2026-12-10 20:07:38.597026+05:30	2026-12-10 20:07:38.597026+05:30
730	706	3	3	20	f	2026-12-10 20:07:38.608566+05:30	2026-12-10 20:07:38.608566+05:30
731	706	4	4	20	f	2026-12-10 20:07:38.608566+05:30	2026-12-10 20:07:38.608566+05:30
732	706	2	2	25	f	2026-12-10 20:07:38.608566+05:30	2026-12-10 20:07:38.608566+05:30
733	706	1	1	35	f	2026-12-10 20:07:38.608566+05:30	2026-12-10 20:07:38.608566+05:30
734	708	8	8	35	f	2026-12-10 20:07:38.611661+05:30	2026-12-10 20:07:38.611661+05:30
735	708	9	9	25	f	2026-12-10 20:07:38.611661+05:30	2026-12-10 20:07:38.611661+05:30
736	708	10	10	20	f	2026-12-10 20:07:38.611661+05:30	2026-12-10 20:07:38.611661+05:30
737	708	11	11	20	f	2026-12-10 20:07:38.611661+05:30	2026-12-10 20:07:38.611661+05:30
738	709	12	12	40	f	2026-12-10 20:07:38.613791+05:30	2026-12-10 20:07:38.613791+05:30
739	709	13	13	30	f	2026-12-10 20:07:38.613791+05:30	2026-12-10 20:07:38.613791+05:30
740	709	14	14	30	f	2026-12-10 20:07:38.613791+05:30	2026-12-10 20:07:38.613791+05:30
741	710	15	15	50	f	2026-12-10 20:07:38.615857+05:30	2026-12-10 20:07:38.615857+05:30
742	710	16	16	25	f	2026-12-10 20:07:38.615857+05:30	2026-12-10 20:07:38.615857+05:30
743	710	17	17	25	f	2026-12-10 20:07:38.615857+05:30	2026-12-10 20:07:38.615857+05:30
744	711	7	44	40	f	2026-12-10 20:07:38.618487+05:30	2026-12-10 20:07:38.618487+05:30
745	712	5	45	40	f	2026-12-10 20:07:38.620591+05:30	2026-12-10 20:07:38.620591+05:30
746	713	22	22	30	f	2026-12-10 20:07:38.622586+05:30	2026-12-10 20:07:38.622586+05:30
747	713	23	23	20	f	2026-12-10 20:07:38.622586+05:30	2026-12-10 20:07:38.622586+05:30
748	713	24	24	30	f	2026-12-10 20:07:38.622586+05:30	2026-12-10 20:07:38.622586+05:30
749	713	25	25	20	f	2026-12-10 20:07:38.622586+05:30	2026-12-10 20:07:38.622586+05:30
750	717	18	18	35	f	2026-12-10 20:07:38.628123+05:30	2026-12-10 20:07:38.628123+05:30
751	717	19	19	25	f	2026-12-10 20:07:38.628123+05:30	2026-12-10 20:07:38.628123+05:30
752	717	20	20	20	f	2026-12-10 20:07:38.628123+05:30	2026-12-10 20:07:38.628123+05:30
753	717	21	21	20	f	2026-12-10 20:07:38.628123+05:30	2026-12-10 20:07:38.628123+05:30
754	719	28	31	70	f	2026-12-10 20:07:38.631111+05:30	2026-12-10 20:07:38.631111+05:30
755	720	27	30	70	f	2026-12-10 20:07:38.632108+05:30	2026-12-10 20:07:38.632108+05:30
756	721	26	28	70	f	2026-12-10 20:07:38.634786+05:30	2026-12-10 20:07:38.634786+05:30
757	722	29	32	60	f	2026-12-10 20:07:38.636815+05:30	2026-12-10 20:07:38.636815+05:30
758	723	26	29	60	f	2026-12-10 20:07:38.638317+05:30	2026-12-10 20:07:38.638317+05:30
759	727	30	33	60	f	2026-12-10 20:07:38.642934+05:30	2026-12-10 20:07:38.642934+05:30
760	729	32	38	60	f	2026-12-10 20:07:38.646077+05:30	2026-12-10 20:07:38.646077+05:30
761	730	30	34	60	f	2026-12-10 20:07:38.647551+05:30	2026-12-10 20:07:38.647551+05:30
762	731	30	35	60	f	2026-12-10 20:07:38.649566+05:30	2026-12-10 20:07:38.649566+05:30
763	732	30	36	60	f	2026-12-10 20:07:38.65057+05:30	2026-12-10 20:07:38.65057+05:30
764	733	33	39	60	f	2026-12-10 20:07:38.652943+05:30	2026-12-10 20:07:38.652943+05:30
765	734	31	40	50	f	2026-12-10 20:07:38.654778+05:30	2026-12-10 20:07:38.654778+05:30
766	738	3	3	20	f	2026-12-10 20:07:38.665801+05:30	2026-12-10 20:07:38.665801+05:30
767	738	4	4	20	f	2026-12-10 20:07:38.665801+05:30	2026-12-10 20:07:38.665801+05:30
768	738	2	2	25	f	2026-12-10 20:07:38.665801+05:30	2026-12-10 20:07:38.665801+05:30
769	738	1	1	35	f	2026-12-10 20:07:38.665801+05:30	2026-12-10 20:07:38.665801+05:30
770	739	6	6	30	f	2026-12-10 20:07:38.668336+05:30	2026-12-10 20:07:38.668336+05:30
771	739	7	7	30	f	2026-12-10 20:07:38.668336+05:30	2026-12-10 20:07:38.668336+05:30
772	739	5	5	40	f	2026-12-10 20:07:38.668336+05:30	2026-12-10 20:07:38.668336+05:30
773	740	8	8	35	f	2026-12-10 20:07:38.671335+05:30	2026-12-10 20:07:38.671335+05:30
774	740	9	9	25	f	2026-12-10 20:07:38.671335+05:30	2026-12-10 20:07:38.671335+05:30
775	740	10	10	20	f	2026-12-10 20:07:38.671335+05:30	2026-12-10 20:07:38.671335+05:30
776	740	11	11	20	f	2026-12-10 20:07:38.671335+05:30	2026-12-10 20:07:38.671335+05:30
777	741	12	12	40	f	2026-12-10 20:07:38.674413+05:30	2026-12-10 20:07:38.674413+05:30
778	741	13	13	30	f	2026-12-10 20:07:38.674413+05:30	2026-12-10 20:07:38.674413+05:30
779	741	14	14	30	f	2026-12-10 20:07:38.674413+05:30	2026-12-10 20:07:38.674413+05:30
780	742	15	15	50	f	2026-12-10 20:07:38.676952+05:30	2026-12-10 20:07:38.676952+05:30
781	742	16	16	25	f	2026-12-10 20:07:38.676952+05:30	2026-12-10 20:07:38.676952+05:30
782	742	17	17	25	f	2026-12-10 20:07:38.676952+05:30	2026-12-10 20:07:38.676952+05:30
783	745	22	22	30	f	2026-12-10 20:07:38.681056+05:30	2026-12-10 20:07:38.681056+05:30
784	745	23	23	20	f	2026-12-10 20:07:38.681056+05:30	2026-12-10 20:07:38.681056+05:30
785	745	24	24	30	f	2026-12-10 20:07:38.681056+05:30	2026-12-10 20:07:38.681056+05:30
786	745	25	25	20	f	2026-12-10 20:07:38.681056+05:30	2026-12-10 20:07:38.681056+05:30
787	749	18	18	35	f	2026-12-10 20:07:38.686288+05:30	2026-12-10 20:07:38.686288+05:30
788	749	19	19	25	f	2026-12-10 20:07:38.686288+05:30	2026-12-10 20:07:38.686288+05:30
789	749	20	20	20	f	2026-12-10 20:07:38.686288+05:30	2026-12-10 20:07:38.686288+05:30
790	749	21	21	20	f	2026-12-10 20:07:38.686288+05:30	2026-12-10 20:07:38.686288+05:30
791	750	29	27	30	f	2026-12-10 20:07:38.688601+05:30	2026-12-10 20:07:38.688601+05:30
792	750	26	26	60	f	2026-12-10 20:07:38.688601+05:30	2026-12-10 20:07:38.688601+05:30
793	751	28	31	70	f	2026-12-10 20:07:38.691621+05:30	2026-12-10 20:07:38.691621+05:30
794	752	27	30	70	f	2026-12-10 20:07:38.694053+05:30	2026-12-10 20:07:38.694053+05:30
795	754	29	32	60	f	2026-12-10 20:07:38.696777+05:30	2026-12-10 20:07:38.696777+05:30
796	755	26	29	60	f	2026-12-10 20:07:38.697803+05:30	2026-12-10 20:07:38.697803+05:30
797	759	30	33	60	f	2026-12-10 20:07:38.702377+05:30	2026-12-10 20:07:38.702377+05:30
798	760	31	37	60	f	2026-12-10 20:07:38.703886+05:30	2026-12-10 20:07:38.703886+05:30
799	761	32	38	60	f	2026-12-10 20:07:38.706185+05:30	2026-12-10 20:07:38.706185+05:30
800	763	30	35	60	f	2026-12-10 20:07:38.70871+05:30	2026-12-10 20:07:38.70871+05:30
801	764	30	36	60	f	2026-12-10 20:07:38.709714+05:30	2026-12-10 20:07:38.709714+05:30
802	765	33	39	60	f	2026-12-10 20:07:38.712024+05:30	2026-12-10 20:07:38.712024+05:30
803	774	15	15	50	f	2026-12-10 20:07:38.727707+05:30	2026-12-10 20:07:38.727707+05:30
804	782	26	26	60	f	2026-12-10 20:07:38.735953+05:30	2026-12-10 20:07:38.735953+05:30
805	785	26	28	70	f	2026-12-10 20:07:38.73949+05:30	2026-12-10 20:07:38.73949+05:30
806	787	26	29	60	f	2026-12-10 20:07:38.742591+05:30	2026-12-10 20:07:38.742591+05:30
807	791	30	33	60	f	2026-12-10 20:07:38.746891+05:30	2026-12-10 20:07:38.746891+05:30
808	794	30	34	60	f	2026-12-10 20:07:38.75057+05:30	2026-12-10 20:07:38.75057+05:30
809	796	30	36	60	f	2026-12-10 20:07:38.75368+05:30	2026-12-10 20:07:38.75368+05:30
810	802	2	2	25	f	2026-12-10 20:07:38.76553+05:30	2026-12-10 20:07:38.76553+05:30
811	802	4	4	20	f	2026-12-10 20:07:38.76553+05:30	2026-12-10 20:07:38.76553+05:30
812	802	1	1	35	f	2026-12-10 20:07:38.76553+05:30	2026-12-10 20:07:38.76553+05:30
813	803	6	6	30	f	2026-12-10 20:07:38.768674+05:30	2026-12-10 20:07:38.768674+05:30
814	803	5	5	40	f	2026-12-10 20:07:38.768674+05:30	2026-12-10 20:07:38.768674+05:30
815	803	7	7	30	f	2026-12-10 20:07:38.768674+05:30	2026-12-10 20:07:38.768674+05:30
816	804	8	8	35	f	2026-12-10 20:07:38.770814+05:30	2026-12-10 20:07:38.770814+05:30
817	804	9	9	25	f	2026-12-10 20:07:38.770814+05:30	2026-12-10 20:07:38.770814+05:30
818	804	10	10	20	f	2026-12-10 20:07:38.770814+05:30	2026-12-10 20:07:38.770814+05:30
819	804	11	11	20	f	2026-12-10 20:07:38.770814+05:30	2026-12-10 20:07:38.770814+05:30
820	805	12	12	40	f	2026-12-10 20:07:38.773826+05:30	2026-12-10 20:07:38.773826+05:30
821	805	13	13	30	f	2026-12-10 20:07:38.773826+05:30	2026-12-10 20:07:38.773826+05:30
822	805	14	14	30	f	2026-12-10 20:07:38.773826+05:30	2026-12-10 20:07:38.773826+05:30
823	806	15	15	50	f	2026-12-10 20:07:38.77612+05:30	2026-12-10 20:07:38.77612+05:30
824	806	16	16	25	f	2026-12-10 20:07:38.77612+05:30	2026-12-10 20:07:38.77612+05:30
825	806	17	17	25	f	2026-12-10 20:07:38.77612+05:30	2026-12-10 20:07:38.77612+05:30
826	809	22	22	30	f	2026-12-10 20:07:38.781937+05:30	2026-12-10 20:07:38.781937+05:30
827	809	23	23	20	f	2026-12-10 20:07:38.781937+05:30	2026-12-10 20:07:38.781937+05:30
828	809	24	24	30	f	2026-12-10 20:07:38.781937+05:30	2026-12-10 20:07:38.781937+05:30
829	809	25	25	20	f	2026-12-10 20:07:38.781937+05:30	2026-12-10 20:07:38.781937+05:30
830	813	18	18	35	f	2026-12-10 20:07:38.787518+05:30	2026-12-10 20:07:38.787518+05:30
831	813	19	19	25	f	2026-12-10 20:07:38.787518+05:30	2026-12-10 20:07:38.787518+05:30
832	813	20	20	20	f	2026-12-10 20:07:38.787518+05:30	2026-12-10 20:07:38.787518+05:30
833	813	21	21	20	f	2026-12-10 20:07:38.787518+05:30	2026-12-10 20:07:38.787518+05:30
834	814	26	26	60	f	2026-12-10 20:07:38.789551+05:30	2026-12-10 20:07:38.789551+05:30
835	814	29	27	30	f	2026-12-10 20:07:38.789551+05:30	2026-12-10 20:07:38.789551+05:30
836	815	28	31	70	f	2026-12-10 20:07:38.791842+05:30	2026-12-10 20:07:38.791842+05:30
837	816	27	30	70	f	2026-12-10 20:07:38.793855+05:30	2026-12-10 20:07:38.793855+05:30
838	817	26	28	70	f	2026-12-10 20:07:38.795855+05:30	2026-12-10 20:07:38.795855+05:30
839	818	29	32	60	f	2026-12-10 20:07:38.797172+05:30	2026-12-10 20:07:38.797172+05:30
840	819	26	29	60	f	2026-12-10 20:07:38.799172+05:30	2026-12-10 20:07:38.799172+05:30
841	823	30	33	60	f	2026-12-10 20:07:38.804569+05:30	2026-12-10 20:07:38.804569+05:30
842	824	31	37	60	f	2026-12-10 20:07:38.80614+05:30	2026-12-10 20:07:38.80614+05:30
843	825	32	38	60	f	2026-12-10 20:07:38.807137+05:30	2026-12-10 20:07:38.807137+05:30
844	826	30	34	60	f	2026-12-10 20:07:38.809138+05:30	2026-12-10 20:07:38.809138+05:30
845	827	30	35	60	f	2026-12-10 20:07:38.81114+05:30	2026-12-10 20:07:38.81114+05:30
846	829	33	39	60	f	2026-12-10 20:07:38.813672+05:30	2026-12-10 20:07:38.813672+05:30
847	835	5	5	40	f	2026-12-10 20:07:38.822502+05:30	2026-12-10 20:07:38.822502+05:30
848	838	15	15	50	f	2026-12-10 20:07:38.82658+05:30	2026-12-10 20:07:38.82658+05:30
849	846	26	26	60	f	2026-12-10 20:07:38.833971+05:30	2026-12-10 20:07:38.833971+05:30
850	848	27	30	70	f	2026-12-10 20:07:38.836321+05:30	2026-12-10 20:07:38.836321+05:30
851	849	26	28	70	f	2026-12-10 20:07:38.83732+05:30	2026-12-10 20:07:38.83732+05:30
852	851	26	29	60	f	2026-12-10 20:07:38.840172+05:30	2026-12-10 20:07:38.840172+05:30
853	855	30	33	60	f	2026-12-10 20:07:38.844691+05:30	2026-12-10 20:07:38.844691+05:30
854	856	31	37	60	f	2026-12-10 20:07:38.846747+05:30	2026-12-10 20:07:38.846747+05:30
855	858	30	34	60	f	2026-12-10 20:07:38.849128+05:30	2026-12-10 20:07:38.849128+05:30
856	859	30	35	60	f	2026-12-10 20:07:38.850637+05:30	2026-12-10 20:07:38.850637+05:30
857	860	30	36	60	f	2026-12-10 20:07:38.852707+05:30	2026-12-10 20:07:38.852707+05:30
858	861	33	39	60	f	2026-12-10 20:07:38.854216+05:30	2026-12-10 20:07:38.854216+05:30
859	866	3	3	20	f	2026-12-10 20:07:38.864888+05:30	2026-12-10 20:07:38.864888+05:30
860	866	4	4	20	f	2026-12-10 20:07:38.864888+05:30	2026-12-10 20:07:38.864888+05:30
861	866	2	2	25	f	2026-12-10 20:07:38.864888+05:30	2026-12-10 20:07:38.864888+05:30
862	866	1	1	35	f	2026-12-10 20:07:38.864888+05:30	2026-12-10 20:07:38.864888+05:30
863	867	6	6	30	f	2026-12-10 20:07:38.867408+05:30	2026-12-10 20:07:38.867408+05:30
864	867	5	5	40	f	2026-12-10 20:07:38.867408+05:30	2026-12-10 20:07:38.867408+05:30
865	867	7	7	30	f	2026-12-10 20:07:38.867408+05:30	2026-12-10 20:07:38.867408+05:30
866	868	8	8	35	f	2026-12-10 20:07:38.870413+05:30	2026-12-10 20:07:38.870413+05:30
867	868	9	9	25	f	2026-12-10 20:07:38.870413+05:30	2026-12-10 20:07:38.870413+05:30
868	868	10	10	20	f	2026-12-10 20:07:38.870413+05:30	2026-12-10 20:07:38.870413+05:30
869	868	11	11	20	f	2026-12-10 20:07:38.870413+05:30	2026-12-10 20:07:38.870413+05:30
870	869	12	12	40	f	2026-12-10 20:07:38.872416+05:30	2026-12-10 20:07:38.872416+05:30
871	869	13	13	30	f	2026-12-10 20:07:38.872416+05:30	2026-12-10 20:07:38.872416+05:30
872	869	14	14	30	f	2026-12-10 20:07:38.872416+05:30	2026-12-10 20:07:38.872416+05:30
873	870	15	15	50	f	2026-12-10 20:07:38.874927+05:30	2026-12-10 20:07:38.874927+05:30
874	870	16	16	25	f	2026-12-10 20:07:38.874927+05:30	2026-12-10 20:07:38.874927+05:30
875	870	17	17	25	f	2026-12-10 20:07:38.874927+05:30	2026-12-10 20:07:38.874927+05:30
876	873	22	22	30	f	2026-12-10 20:07:38.87958+05:30	2026-12-10 20:07:38.87958+05:30
877	873	23	23	20	f	2026-12-10 20:07:38.87958+05:30	2026-12-10 20:07:38.87958+05:30
878	873	24	24	30	f	2026-12-10 20:07:38.87958+05:30	2026-12-10 20:07:38.87958+05:30
879	873	25	25	20	f	2026-12-10 20:07:38.87958+05:30	2026-12-10 20:07:38.87958+05:30
880	877	18	18	35	f	2026-12-10 20:07:38.884701+05:30	2026-12-10 20:07:38.884701+05:30
881	877	19	19	25	f	2026-12-10 20:07:38.884701+05:30	2026-12-10 20:07:38.884701+05:30
882	877	20	20	20	f	2026-12-10 20:07:38.884701+05:30	2026-12-10 20:07:38.884701+05:30
883	877	21	21	20	f	2026-12-10 20:07:38.884701+05:30	2026-12-10 20:07:38.884701+05:30
884	878	26	26	60	f	2026-12-10 20:07:38.886902+05:30	2026-12-10 20:07:38.886902+05:30
885	878	29	27	30	f	2026-12-10 20:07:38.886902+05:30	2026-12-10 20:07:38.886902+05:30
886	879	28	31	70	f	2026-12-10 20:07:38.888918+05:30	2026-12-10 20:07:38.888918+05:30
887	880	27	30	70	f	2026-12-10 20:07:38.890918+05:30	2026-12-10 20:07:38.890918+05:30
888	881	26	28	70	f	2026-12-10 20:07:38.891919+05:30	2026-12-10 20:07:38.891919+05:30
889	882	29	32	60	f	2026-12-10 20:07:38.89398+05:30	2026-12-10 20:07:38.89398+05:30
890	887	30	33	60	f	2026-12-10 20:07:38.899641+05:30	2026-12-10 20:07:38.899641+05:30
891	888	31	37	60	f	2026-12-10 20:07:38.901789+05:30	2026-12-10 20:07:38.901789+05:30
892	889	32	38	60	f	2026-12-10 20:07:38.903105+05:30	2026-12-10 20:07:38.903105+05:30
893	890	30	34	60	f	2026-12-10 20:07:38.905355+05:30	2026-12-10 20:07:38.905355+05:30
894	891	30	35	60	f	2026-12-10 20:07:38.906495+05:30	2026-12-10 20:07:38.906495+05:30
895	892	30	36	60	f	2026-12-10 20:07:38.908764+05:30	2026-12-10 20:07:38.908764+05:30
896	898	3	3	20	f	2026-12-10 20:07:38.921389+05:30	2026-12-10 20:07:38.921389+05:30
897	898	4	4	20	f	2026-12-10 20:07:38.921389+05:30	2026-12-10 20:07:38.921389+05:30
898	898	2	2	25	f	2026-12-10 20:07:38.921389+05:30	2026-12-10 20:07:38.921389+05:30
899	898	1	1	35	f	2026-12-10 20:07:38.921389+05:30	2026-12-10 20:07:38.921389+05:30
900	899	6	6	30	f	2026-12-10 20:07:38.924817+05:30	2026-12-10 20:07:38.924817+05:30
901	899	5	5	40	f	2026-12-10 20:07:38.924817+05:30	2026-12-10 20:07:38.924817+05:30
902	899	7	7	30	f	2026-12-10 20:07:38.924817+05:30	2026-12-10 20:07:38.924817+05:30
903	900	8	8	35	f	2026-12-10 20:07:38.927278+05:30	2026-12-10 20:07:38.927278+05:30
904	900	9	9	25	f	2026-12-10 20:07:38.927278+05:30	2026-12-10 20:07:38.927278+05:30
905	900	10	10	20	f	2026-12-10 20:07:38.927278+05:30	2026-12-10 20:07:38.927278+05:30
906	900	11	11	20	f	2026-12-10 20:07:38.927278+05:30	2026-12-10 20:07:38.927278+05:30
907	901	12	12	40	f	2026-12-10 20:07:38.930331+05:30	2026-12-10 20:07:38.930331+05:30
908	901	13	13	30	f	2026-12-10 20:07:38.930331+05:30	2026-12-10 20:07:38.930331+05:30
909	901	14	14	30	f	2026-12-10 20:07:38.930331+05:30	2026-12-10 20:07:38.930331+05:30
910	905	22	22	30	f	2026-12-10 20:07:38.935307+05:30	2026-12-10 20:07:38.935307+05:30
911	905	23	23	20	f	2026-12-10 20:07:38.935307+05:30	2026-12-10 20:07:38.935307+05:30
912	905	24	24	30	f	2026-12-10 20:07:38.935307+05:30	2026-12-10 20:07:38.935307+05:30
913	905	25	25	20	f	2026-12-10 20:07:38.935307+05:30	2026-12-10 20:07:38.935307+05:30
914	909	18	18	35	f	2026-12-10 20:07:38.941832+05:30	2026-12-10 20:07:38.941832+05:30
915	909	19	19	25	f	2026-12-10 20:07:38.941832+05:30	2026-12-10 20:07:38.941832+05:30
916	909	20	20	20	f	2026-12-10 20:07:38.941832+05:30	2026-12-10 20:07:38.941832+05:30
917	909	21	21	20	f	2026-12-10 20:07:38.941832+05:30	2026-12-10 20:07:38.941832+05:30
918	910	26	26	60	f	2026-12-10 20:07:38.944976+05:30	2026-12-10 20:07:38.944976+05:30
919	910	29	27	30	f	2026-12-10 20:07:38.944976+05:30	2026-12-10 20:07:38.944976+05:30
920	911	28	31	70	f	2026-12-10 20:07:38.945984+05:30	2026-12-10 20:07:38.945984+05:30
921	913	26	28	70	f	2026-12-10 20:07:38.949102+05:30	2026-12-10 20:07:38.949102+05:30
922	914	29	32	60	f	2026-12-10 20:07:38.951641+05:30	2026-12-10 20:07:38.951641+05:30
923	915	26	29	60	f	2026-12-10 20:07:38.953034+05:30	2026-12-10 20:07:38.953034+05:30
924	916	27	49	40	f	2026-12-10 20:07:38.955628+05:30	2026-12-10 20:07:38.955628+05:30
925	920	31	37	60	f	2026-12-10 20:07:38.960525+05:30	2026-12-10 20:07:38.960525+05:30
926	921	32	38	60	f	2026-12-10 20:07:38.961681+05:30	2026-12-10 20:07:38.961681+05:30
927	922	30	34	60	f	2026-12-10 20:07:38.963713+05:30	2026-12-10 20:07:38.963713+05:30
928	923	30	35	60	f	2026-12-10 20:07:38.965209+05:30	2026-12-10 20:07:38.965209+05:30
929	924	30	36	60	f	2026-12-10 20:07:38.967242+05:30	2026-12-10 20:07:38.967242+05:30
930	925	33	39	60	f	2026-12-10 20:07:38.969836+05:30	2026-12-10 20:07:38.969836+05:30
931	930	3	3	20	f	2026-12-10 20:07:38.980679+05:30	2026-12-10 20:07:38.980679+05:30
932	930	4	4	20	f	2026-12-10 20:07:38.980679+05:30	2026-12-10 20:07:38.980679+05:30
933	930	2	2	25	f	2026-12-10 20:07:38.980679+05:30	2026-12-10 20:07:38.980679+05:30
934	930	1	1	35	f	2026-12-10 20:07:38.980679+05:30	2026-12-10 20:07:38.980679+05:30
935	932	8	8	35	f	2026-12-10 20:07:38.984534+05:30	2026-12-10 20:07:38.984534+05:30
936	932	9	9	25	f	2026-12-10 20:07:38.984534+05:30	2026-12-10 20:07:38.984534+05:30
937	932	10	10	20	f	2026-12-10 20:07:38.984534+05:30	2026-12-10 20:07:38.984534+05:30
938	932	11	11	20	f	2026-12-10 20:07:38.984534+05:30	2026-12-10 20:07:38.984534+05:30
939	933	12	12	40	f	2026-12-10 20:07:38.986643+05:30	2026-12-10 20:07:38.986643+05:30
940	933	13	13	30	f	2026-12-10 20:07:38.986643+05:30	2026-12-10 20:07:38.986643+05:30
941	933	14	14	30	f	2026-12-10 20:07:38.986643+05:30	2026-12-10 20:07:38.986643+05:30
942	934	15	15	50	f	2026-12-10 20:07:38.989331+05:30	2026-12-10 20:07:38.989331+05:30
943	934	16	16	25	f	2026-12-10 20:07:38.989331+05:30	2026-12-10 20:07:38.989331+05:30
944	934	17	17	25	f	2026-12-10 20:07:38.989331+05:30	2026-12-10 20:07:38.989331+05:30
945	935	7	44	40	f	2026-12-10 20:07:38.990989+05:30	2026-12-10 20:07:38.990989+05:30
946	936	5	45	40	f	2026-12-10 20:07:38.992989+05:30	2026-12-10 20:07:38.992989+05:30
947	937	22	22	30	f	2026-12-10 20:07:38.99615+05:30	2026-12-10 20:07:38.99615+05:30
948	937	23	23	20	f	2026-12-10 20:07:38.99615+05:30	2026-12-10 20:07:38.99615+05:30
949	937	24	24	30	f	2026-12-10 20:07:38.99615+05:30	2026-12-10 20:07:38.99615+05:30
950	937	25	25	20	f	2026-12-10 20:07:38.99615+05:30	2026-12-10 20:07:38.99615+05:30
951	941	18	18	35	f	2026-12-10 20:07:39.001127+05:30	2026-12-10 20:07:39.001127+05:30
952	941	19	19	25	f	2026-12-10 20:07:39.001127+05:30	2026-12-10 20:07:39.001127+05:30
953	941	20	20	20	f	2026-12-10 20:07:39.001127+05:30	2026-12-10 20:07:39.001127+05:30
954	941	21	21	20	f	2026-12-10 20:07:39.001127+05:30	2026-12-10 20:07:39.001127+05:30
955	943	28	31	70	f	2026-12-10 20:07:39.003935+05:30	2026-12-10 20:07:39.003935+05:30
956	944	27	30	70	f	2026-12-10 20:07:39.006257+05:30	2026-12-10 20:07:39.006257+05:30
957	945	26	28	70	f	2026-12-10 20:07:39.007257+05:30	2026-12-10 20:07:39.007257+05:30
958	946	29	32	60	f	2026-12-10 20:07:39.008729+05:30	2026-12-10 20:07:39.008729+05:30
959	947	26	29	60	f	2026-12-10 20:07:39.010864+05:30	2026-12-10 20:07:39.010864+05:30
960	951	30	33	60	f	2026-12-10 20:07:39.016003+05:30	2026-12-10 20:07:39.016003+05:30
961	953	32	38	60	f	2026-12-10 20:07:39.019221+05:30	2026-12-10 20:07:39.019221+05:30
962	954	30	34	60	f	2026-12-10 20:07:39.021342+05:30	2026-12-10 20:07:39.021342+05:30
963	955	30	35	60	f	2026-12-10 20:07:39.022374+05:30	2026-12-10 20:07:39.022374+05:30
964	956	30	36	60	f	2026-12-10 20:07:39.024406+05:30	2026-12-10 20:07:39.024406+05:30
965	957	33	39	60	f	2026-12-10 20:07:39.026951+05:30	2026-12-10 20:07:39.026951+05:30
966	958	31	40	50	f	2026-12-10 20:07:39.027947+05:30	2026-12-10 20:07:39.027947+05:30
967	962	3	3	20	f	2026-12-10 20:07:39.039102+05:30	2026-12-10 20:07:39.039102+05:30
968	962	4	4	20	f	2026-12-10 20:07:39.039102+05:30	2026-12-10 20:07:39.039102+05:30
969	962	2	2	25	f	2026-12-10 20:07:39.039102+05:30	2026-12-10 20:07:39.039102+05:30
970	962	1	1	35	f	2026-12-10 20:07:39.039102+05:30	2026-12-10 20:07:39.039102+05:30
971	963	6	6	30	f	2026-12-10 20:07:39.041603+05:30	2026-12-10 20:07:39.041603+05:30
972	963	7	7	30	f	2026-12-10 20:07:39.041603+05:30	2026-12-10 20:07:39.041603+05:30
973	963	5	5	40	f	2026-12-10 20:07:39.041603+05:30	2026-12-10 20:07:39.041603+05:30
974	964	8	8	35	f	2026-12-10 20:07:39.044227+05:30	2026-12-10 20:07:39.044227+05:30
975	964	9	9	25	f	2026-12-10 20:07:39.044227+05:30	2026-12-10 20:07:39.044227+05:30
976	964	10	10	20	f	2026-12-10 20:07:39.044227+05:30	2026-12-10 20:07:39.044227+05:30
977	964	11	11	20	f	2026-12-10 20:07:39.044227+05:30	2026-12-10 20:07:39.044227+05:30
978	965	12	12	40	f	2026-12-10 20:07:39.046228+05:30	2026-12-10 20:07:39.046228+05:30
979	965	13	13	30	f	2026-12-10 20:07:39.046228+05:30	2026-12-10 20:07:39.046228+05:30
980	965	14	14	30	f	2026-12-10 20:07:39.046228+05:30	2026-12-10 20:07:39.046228+05:30
981	966	15	15	50	f	2026-12-10 20:07:39.049231+05:30	2026-12-10 20:07:39.049231+05:30
982	966	16	16	25	f	2026-12-10 20:07:39.049231+05:30	2026-12-10 20:07:39.049231+05:30
983	966	17	17	25	f	2026-12-10 20:07:39.049231+05:30	2026-12-10 20:07:39.049231+05:30
984	969	22	22	30	f	2026-12-10 20:07:39.052852+05:30	2026-12-10 20:07:39.052852+05:30
985	969	23	23	20	f	2026-12-10 20:07:39.052852+05:30	2026-12-10 20:07:39.052852+05:30
986	969	24	24	30	f	2026-12-10 20:07:39.052852+05:30	2026-12-10 20:07:39.052852+05:30
987	969	25	25	20	f	2026-12-10 20:07:39.052852+05:30	2026-12-10 20:07:39.052852+05:30
988	973	18	18	35	f	2026-12-10 20:07:39.058863+05:30	2026-12-10 20:07:39.058863+05:30
989	973	19	19	25	f	2026-12-10 20:07:39.058863+05:30	2026-12-10 20:07:39.058863+05:30
990	973	20	20	20	f	2026-12-10 20:07:39.058863+05:30	2026-12-10 20:07:39.058863+05:30
991	973	21	21	20	f	2026-12-10 20:07:39.058863+05:30	2026-12-10 20:07:39.058863+05:30
992	974	26	26	60	f	2026-12-10 20:07:39.060861+05:30	2026-12-10 20:07:39.060861+05:30
993	974	29	27	30	f	2026-12-10 20:07:39.060861+05:30	2026-12-10 20:07:39.060861+05:30
994	975	28	31	70	f	2026-12-10 20:07:39.063371+05:30	2026-12-10 20:07:39.063371+05:30
995	976	27	30	70	f	2026-12-10 20:07:39.064743+05:30	2026-12-10 20:07:39.064743+05:30
996	978	29	32	60	f	2026-12-10 20:07:39.067253+05:30	2026-12-10 20:07:39.067253+05:30
997	979	26	29	60	f	2026-12-10 20:07:39.069293+05:30	2026-12-10 20:07:39.069293+05:30
998	983	30	33	60	f	2026-12-10 20:07:39.0738+05:30	2026-12-10 20:07:39.0738+05:30
999	984	31	37	60	f	2026-12-10 20:07:39.076109+05:30	2026-12-10 20:07:39.076109+05:30
1000	985	32	38	60	f	2026-12-10 20:07:39.07811+05:30	2026-12-10 20:07:39.07811+05:30
1001	987	30	35	60	f	2026-12-10 20:07:39.080415+05:30	2026-12-10 20:07:39.080415+05:30
1002	988	30	36	60	f	2026-12-10 20:07:39.082416+05:30	2026-12-10 20:07:39.082416+05:30
1003	989	33	39	60	f	2026-12-10 20:07:39.083909+05:30	2026-12-10 20:07:39.083909+05:30
\.


--
-- Data for Name: rosters; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rosters (id, name, month, year, scope, scope_id, version, parent_roster_id, status, generated_by, validated_at, published_at, notes, created_at, updated_at) FROM stdin;
1	December 2026 Roster (Company v1)	12	2026	company	\N	1	\N	Draft	System Seed	\N	\N	Initial baseline monthly roster generated during database setup.	2026-12-10 20:07:37.348383+05:30	2026-12-10 20:07:39.393879+05:30
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, email, name, password_hash, role, is_active, created_at, updated_at) FROM stdin;
1	admin@datastraw.com	Operations Manager	scrypt:32768:8:1$rkz5Xee7rDW6i75e$94459b6d4a9fa6d9e93be5e0afdf31a6b0d5831a982d746c950279513546dabcd95e3bc25768f81438b27593785e5697cd5f8245a424263f37949e0804ced7d2	operations_manager	t	2026-12-10 20:07:36.511678+05:30	2026-12-10 20:07:36.511678+05:30
\.


--
-- Name: brand_processes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.brand_processes_id_seq', 33, true);


--
-- Name: brands_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.brands_id_seq', 10, true);


--
-- Name: coverage_requirements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.coverage_requirements_id_seq', 1, true);


--
-- Name: employee_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employee_assignments_id_seq', 52, true);


--
-- Name: employee_availability_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employee_availability_id_seq', 1, true);


--
-- Name: employee_comp_offs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employee_comp_offs_id_seq', 1, true);


--
-- Name: employee_leaves_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employee_leaves_id_seq', 4, true);


--
-- Name: employee_weekly_offs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employee_weekly_offs_id_seq', 32, true);


--
-- Name: employees_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employees_id_seq', 34, true);


--
-- Name: operating_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.operating_rules_id_seq', 33, true);


--
-- Name: pods_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pods_id_seq', 3, true);


--
-- Name: processes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.processes_id_seq', 5, true);


--
-- Name: public_holidays_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.public_holidays_id_seq', 3, true);


--
-- Name: roster_change_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roster_change_history_id_seq', 3, true);


--
-- Name: roster_conflicts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roster_conflicts_id_seq', 331, true);


--
-- Name: roster_entries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roster_entries_id_seq', 992, true);


--
-- Name: roster_entry_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roster_entry_assignments_id_seq', 1003, true);


--
-- Name: rosters_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rosters_id_seq', 1, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 1, true);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: brand_processes brand_processes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brand_processes
    ADD CONSTRAINT brand_processes_pkey PRIMARY KEY (id);


--
-- Name: brands brands_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_pkey PRIMARY KEY (id);


--
-- Name: coverage_requirements coverage_requirements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coverage_requirements
    ADD CONSTRAINT coverage_requirements_pkey PRIMARY KEY (id);


--
-- Name: employee_assignments employee_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_assignments
    ADD CONSTRAINT employee_assignments_pkey PRIMARY KEY (id);


--
-- Name: employee_availability employee_availability_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_availability
    ADD CONSTRAINT employee_availability_pkey PRIMARY KEY (id);


--
-- Name: employee_comp_offs employee_comp_offs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_comp_offs
    ADD CONSTRAINT employee_comp_offs_pkey PRIMARY KEY (id);


--
-- Name: employee_leaves employee_leaves_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_leaves
    ADD CONSTRAINT employee_leaves_pkey PRIMARY KEY (id);


--
-- Name: employee_weekly_offs employee_weekly_offs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_weekly_offs
    ADD CONSTRAINT employee_weekly_offs_pkey PRIMARY KEY (id);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (id);


--
-- Name: operating_rules operating_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.operating_rules
    ADD CONSTRAINT operating_rules_pkey PRIMARY KEY (id);


--
-- Name: pods pods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pods
    ADD CONSTRAINT pods_pkey PRIMARY KEY (id);


--
-- Name: processes processes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.processes
    ADD CONSTRAINT processes_pkey PRIMARY KEY (id);


--
-- Name: public_holidays public_holidays_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.public_holidays
    ADD CONSTRAINT public_holidays_pkey PRIMARY KEY (id);


--
-- Name: roster_change_history roster_change_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_change_history
    ADD CONSTRAINT roster_change_history_pkey PRIMARY KEY (id);


--
-- Name: roster_conflicts roster_conflicts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts
    ADD CONSTRAINT roster_conflicts_pkey PRIMARY KEY (id);


--
-- Name: roster_entries roster_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entries
    ADD CONSTRAINT roster_entries_pkey PRIMARY KEY (id);


--
-- Name: roster_entry_assignments roster_entry_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entry_assignments
    ADD CONSTRAINT roster_entry_assignments_pkey PRIMARY KEY (id);


--
-- Name: rosters rosters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rosters
    ADD CONSTRAINT rosters_pkey PRIMARY KEY (id);


--
-- Name: brand_processes uq_brand_process; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brand_processes
    ADD CONSTRAINT uq_brand_process UNIQUE (brand_id, process_id);


--
-- Name: employee_assignments uq_emp_brand_process_start; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_assignments
    ADD CONSTRAINT uq_emp_brand_process_start UNIQUE (employee_id, brand_process_id, effective_start_date);


--
-- Name: employee_availability uq_employee_availability_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_availability
    ADD CONSTRAINT uq_employee_availability_date UNIQUE (employee_id, date);


--
-- Name: roster_entry_assignments uq_entry_brand_process; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entry_assignments
    ADD CONSTRAINT uq_entry_brand_process UNIQUE (roster_entry_id, brand_process_id);


--
-- Name: coverage_requirements uq_operating_rule_weekday; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coverage_requirements
    ADD CONSTRAINT uq_operating_rule_weekday UNIQUE (operating_rule_id, day_of_week);


--
-- Name: public_holidays uq_public_holiday_date_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.public_holidays
    ADD CONSTRAINT uq_public_holiday_date_name UNIQUE (holiday_date, name);


--
-- Name: roster_entries uq_roster_employee_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entries
    ADD CONSTRAINT uq_roster_employee_date UNIQUE (roster_id, employee_id, roster_date);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: ix_brand_processes_brand_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_brand_processes_brand_id ON public.brand_processes USING btree (brand_id);


--
-- Name: ix_brand_processes_process_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_brand_processes_process_id ON public.brand_processes USING btree (process_id);


--
-- Name: ix_brand_processes_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_brand_processes_status ON public.brand_processes USING btree (status);


--
-- Name: ix_brands_brand_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_brands_brand_code ON public.brands USING btree (brand_code);


--
-- Name: ix_brands_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_brands_name ON public.brands USING btree (name);


--
-- Name: ix_brands_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_brands_status ON public.brands USING btree (status);


--
-- Name: ix_coverage_requirements_operating_rule_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_coverage_requirements_operating_rule_id ON public.coverage_requirements USING btree (operating_rule_id);


--
-- Name: ix_employee_assignments_brand_process_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_assignments_brand_process_id ON public.employee_assignments USING btree (brand_process_id);


--
-- Name: ix_employee_assignments_effective_end_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_assignments_effective_end_date ON public.employee_assignments USING btree (effective_end_date);


--
-- Name: ix_employee_assignments_effective_start_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_assignments_effective_start_date ON public.employee_assignments USING btree (effective_start_date);


--
-- Name: ix_employee_assignments_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_assignments_employee_id ON public.employee_assignments USING btree (employee_id);


--
-- Name: ix_employee_assignments_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_assignments_status ON public.employee_assignments USING btree (status);


--
-- Name: ix_employee_availability_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_availability_date ON public.employee_availability USING btree (date);


--
-- Name: ix_employee_availability_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_availability_employee_id ON public.employee_availability USING btree (employee_id);


--
-- Name: ix_employee_comp_offs_comp_off_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_comp_offs_comp_off_date ON public.employee_comp_offs USING btree (comp_off_date);


--
-- Name: ix_employee_comp_offs_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_comp_offs_employee_id ON public.employee_comp_offs USING btree (employee_id);


--
-- Name: ix_employee_comp_offs_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_comp_offs_status ON public.employee_comp_offs USING btree (status);


--
-- Name: ix_employee_leaves_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_leaves_employee_id ON public.employee_leaves USING btree (employee_id);


--
-- Name: ix_employee_leaves_end_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_leaves_end_date ON public.employee_leaves USING btree (end_date);


--
-- Name: ix_employee_leaves_start_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_leaves_start_date ON public.employee_leaves USING btree (start_date);


--
-- Name: ix_employee_leaves_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_leaves_status ON public.employee_leaves USING btree (status);


--
-- Name: ix_employee_weekly_offs_effective_end_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_weekly_offs_effective_end_date ON public.employee_weekly_offs USING btree (effective_end_date);


--
-- Name: ix_employee_weekly_offs_effective_start_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_weekly_offs_effective_start_date ON public.employee_weekly_offs USING btree (effective_start_date);


--
-- Name: ix_employee_weekly_offs_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_weekly_offs_employee_id ON public.employee_weekly_offs USING btree (employee_id);


--
-- Name: ix_employee_weekly_offs_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employee_weekly_offs_status ON public.employee_weekly_offs USING btree (status);


--
-- Name: ix_employees_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_employees_email ON public.employees USING btree (email);


--
-- Name: ix_employees_employee_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_employees_employee_code ON public.employees USING btree (employee_code);


--
-- Name: ix_employees_employment_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_employment_status ON public.employees USING btree (employment_status);


--
-- Name: ix_employees_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_name ON public.employees USING btree (name);


--
-- Name: ix_employees_pod_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_pod_id ON public.employees USING btree (pod_id);


--
-- Name: ix_operating_rules_brand_process_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_operating_rules_brand_process_id ON public.operating_rules USING btree (brand_process_id);


--
-- Name: ix_operating_rules_effective_end_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_operating_rules_effective_end_date ON public.operating_rules USING btree (effective_end_date);


--
-- Name: ix_operating_rules_effective_start_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_operating_rules_effective_start_date ON public.operating_rules USING btree (effective_start_date);


--
-- Name: ix_operating_rules_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_operating_rules_status ON public.operating_rules USING btree (status);


--
-- Name: ix_pods_lead_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pods_lead_employee_id ON public.pods USING btree (lead_employee_id);


--
-- Name: ix_pods_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_pods_name ON public.pods USING btree (name);


--
-- Name: ix_pods_pod_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_pods_pod_code ON public.pods USING btree (pod_code);


--
-- Name: ix_pods_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pods_status ON public.pods USING btree (status);


--
-- Name: ix_processes_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_processes_name ON public.processes USING btree (name);


--
-- Name: ix_processes_process_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_processes_process_code ON public.processes USING btree (process_code);


--
-- Name: ix_processes_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_processes_status ON public.processes USING btree (status);


--
-- Name: ix_public_holidays_holiday_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_public_holidays_holiday_date ON public.public_holidays USING btree (holiday_date);


--
-- Name: ix_public_holidays_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_public_holidays_status ON public.public_holidays USING btree (status);


--
-- Name: ix_roster_change_history_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_change_history_created_at ON public.roster_change_history USING btree (created_at);


--
-- Name: ix_roster_change_history_roster_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_change_history_roster_id ON public.roster_change_history USING btree (roster_id);


--
-- Name: ix_roster_conflicts_brand_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_brand_id ON public.roster_conflicts USING btree (brand_id);


--
-- Name: ix_roster_conflicts_brand_process_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_brand_process_id ON public.roster_conflicts USING btree (brand_process_id);


--
-- Name: ix_roster_conflicts_conflict_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_conflict_date ON public.roster_conflicts USING btree (conflict_date);


--
-- Name: ix_roster_conflicts_conflict_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_conflict_type ON public.roster_conflicts USING btree (conflict_type);


--
-- Name: ix_roster_conflicts_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_employee_id ON public.roster_conflicts USING btree (employee_id);


--
-- Name: ix_roster_conflicts_process_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_process_id ON public.roster_conflicts USING btree (process_id);


--
-- Name: ix_roster_conflicts_resolution_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_resolution_status ON public.roster_conflicts USING btree (resolution_status);


--
-- Name: ix_roster_conflicts_roster_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_roster_id ON public.roster_conflicts USING btree (roster_id);


--
-- Name: ix_roster_conflicts_severity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_conflicts_severity ON public.roster_conflicts USING btree (severity);


--
-- Name: ix_roster_entries_employee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entries_employee_id ON public.roster_entries USING btree (employee_id);


--
-- Name: ix_roster_entries_roster_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entries_roster_date ON public.roster_entries USING btree (roster_date);


--
-- Name: ix_roster_entries_roster_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entries_roster_id ON public.roster_entries USING btree (roster_id);


--
-- Name: ix_roster_entries_roster_id_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entries_roster_id_date ON public.roster_entries USING btree (roster_id, roster_date);


--
-- Name: ix_roster_entries_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entries_status ON public.roster_entries USING btree (status);


--
-- Name: ix_roster_entry_assignments_brand_process_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entry_assignments_brand_process_id ON public.roster_entry_assignments USING btree (brand_process_id);


--
-- Name: ix_roster_entry_assignments_roster_entry_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_roster_entry_assignments_roster_entry_id ON public.roster_entry_assignments USING btree (roster_entry_id);


--
-- Name: ix_rosters_month; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rosters_month ON public.rosters USING btree (month);


--
-- Name: ix_rosters_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rosters_status ON public.rosters USING btree (status);


--
-- Name: ix_rosters_year; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rosters_year ON public.rosters USING btree (year);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: brand_processes brand_processes_brand_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brand_processes
    ADD CONSTRAINT brand_processes_brand_id_fkey FOREIGN KEY (brand_id) REFERENCES public.brands(id) ON DELETE CASCADE;


--
-- Name: brand_processes brand_processes_process_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brand_processes
    ADD CONSTRAINT brand_processes_process_id_fkey FOREIGN KEY (process_id) REFERENCES public.processes(id) ON DELETE CASCADE;


--
-- Name: coverage_requirements coverage_requirements_operating_rule_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coverage_requirements
    ADD CONSTRAINT coverage_requirements_operating_rule_id_fkey FOREIGN KEY (operating_rule_id) REFERENCES public.operating_rules(id) ON DELETE CASCADE;


--
-- Name: employee_assignments employee_assignments_brand_process_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_assignments
    ADD CONSTRAINT employee_assignments_brand_process_id_fkey FOREIGN KEY (brand_process_id) REFERENCES public.brand_processes(id) ON DELETE CASCADE;


--
-- Name: employee_assignments employee_assignments_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_assignments
    ADD CONSTRAINT employee_assignments_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- Name: employee_availability employee_availability_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_availability
    ADD CONSTRAINT employee_availability_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- Name: employee_comp_offs employee_comp_offs_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_comp_offs
    ADD CONSTRAINT employee_comp_offs_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- Name: employee_leaves employee_leaves_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_leaves
    ADD CONSTRAINT employee_leaves_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- Name: employee_weekly_offs employee_weekly_offs_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_weekly_offs
    ADD CONSTRAINT employee_weekly_offs_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- Name: employees employees_pod_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pod_id_fkey FOREIGN KEY (pod_id) REFERENCES public.pods(id) ON DELETE SET NULL;


--
-- Name: pods fk_pods_lead_employee_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pods
    ADD CONSTRAINT fk_pods_lead_employee_id FOREIGN KEY (lead_employee_id) REFERENCES public.employees(id) ON DELETE SET NULL;


--
-- Name: operating_rules operating_rules_brand_process_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.operating_rules
    ADD CONSTRAINT operating_rules_brand_process_id_fkey FOREIGN KEY (brand_process_id) REFERENCES public.brand_processes(id) ON DELETE CASCADE;


--
-- Name: roster_change_history roster_change_history_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_change_history
    ADD CONSTRAINT roster_change_history_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE SET NULL;


--
-- Name: roster_change_history roster_change_history_roster_entry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_change_history
    ADD CONSTRAINT roster_change_history_roster_entry_id_fkey FOREIGN KEY (roster_entry_id) REFERENCES public.roster_entries(id) ON DELETE SET NULL;


--
-- Name: roster_change_history roster_change_history_roster_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_change_history
    ADD CONSTRAINT roster_change_history_roster_id_fkey FOREIGN KEY (roster_id) REFERENCES public.rosters(id) ON DELETE CASCADE;


--
-- Name: roster_conflicts roster_conflicts_brand_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts
    ADD CONSTRAINT roster_conflicts_brand_id_fkey FOREIGN KEY (brand_id) REFERENCES public.brands(id) ON DELETE SET NULL;


--
-- Name: roster_conflicts roster_conflicts_brand_process_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts
    ADD CONSTRAINT roster_conflicts_brand_process_id_fkey FOREIGN KEY (brand_process_id) REFERENCES public.brand_processes(id) ON DELETE SET NULL;


--
-- Name: roster_conflicts roster_conflicts_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts
    ADD CONSTRAINT roster_conflicts_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE SET NULL;


--
-- Name: roster_conflicts roster_conflicts_process_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts
    ADD CONSTRAINT roster_conflicts_process_id_fkey FOREIGN KEY (process_id) REFERENCES public.processes(id) ON DELETE SET NULL;


--
-- Name: roster_conflicts roster_conflicts_roster_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_conflicts
    ADD CONSTRAINT roster_conflicts_roster_id_fkey FOREIGN KEY (roster_id) REFERENCES public.rosters(id) ON DELETE CASCADE;


--
-- Name: roster_entries roster_entries_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entries
    ADD CONSTRAINT roster_entries_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- Name: roster_entries roster_entries_roster_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entries
    ADD CONSTRAINT roster_entries_roster_id_fkey FOREIGN KEY (roster_id) REFERENCES public.rosters(id) ON DELETE CASCADE;


--
-- Name: roster_entry_assignments roster_entry_assignments_brand_process_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entry_assignments
    ADD CONSTRAINT roster_entry_assignments_brand_process_id_fkey FOREIGN KEY (brand_process_id) REFERENCES public.brand_processes(id) ON DELETE CASCADE;


--
-- Name: roster_entry_assignments roster_entry_assignments_employee_assignment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entry_assignments
    ADD CONSTRAINT roster_entry_assignments_employee_assignment_id_fkey FOREIGN KEY (employee_assignment_id) REFERENCES public.employee_assignments(id) ON DELETE SET NULL;


--
-- Name: roster_entry_assignments roster_entry_assignments_roster_entry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roster_entry_assignments
    ADD CONSTRAINT roster_entry_assignments_roster_entry_id_fkey FOREIGN KEY (roster_entry_id) REFERENCES public.roster_entries(id) ON DELETE CASCADE;


--
-- Name: rosters rosters_parent_roster_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rosters
    ADD CONSTRAINT rosters_parent_roster_id_fkey FOREIGN KEY (parent_roster_id) REFERENCES public.rosters(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict eCbTH5JMbCNAqQqb3obhJJgwrYG8ri2KmFw0R4H9rzH5tLNJBSxCM5Pq3DfbsTv

