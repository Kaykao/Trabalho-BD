--
-- PostgreSQL database dump
--

\restrict mEZX38nmGp7xhFYQKJZOEtY0VYwOucgN3dZdVpydbzVgkMabddo2uFjNjpap3pB

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-03-27 00:11:48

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
-- TOC entry 5081 (class 1262 OID 57832)
-- Name: Mercado; Type: DATABASE; Schema: -; Owner: postgres
--

CREATE DATABASE "Mercado" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'English_United States.1252';


ALTER DATABASE "Mercado" OWNER TO postgres;

\unrestrict mEZX38nmGp7xhFYQKJZOEtY0VYwOucgN3dZdVpydbzVgkMabddo2uFjNjpap3pB
\connect "Mercado"
\restrict mEZX38nmGp7xhFYQKJZOEtY0VYwOucgN3dZdVpydbzVgkMabddo2uFjNjpap3pB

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
-- TOC entry 232 (class 1255 OID 57934)
-- Name: atualizar_estoque(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.atualizar_estoque() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (SELECT quantidade FROM ESTOQUE WHERE produto_id = NEW.produto_id) < NEW.quantidade THEN
        RAISE EXCEPTION 'Estoque insuficiente';
    END IF;

    UPDATE ESTOQUE
    SET 
		quantidade = quantidade - NEW.quantidade,
	 	ultima_atualizacao = CURRENT_TIMESTAMP 
    WHERE produto_id = NEW.produto_id;
	

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.atualizar_estoque() OWNER TO postgres;

--
-- TOC entry 231 (class 1255 OID 57932)
-- Name: atualizar_total_venda(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.atualizar_total_venda() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE VENDA
    SET total = (
        SELECT COALESCE(SUM(subtotal), 0)
        FROM ITEM_VENDA
        WHERE venda_id = COALESCE(NEW.venda_id, OLD.venda_id)
    )
    WHERE id = COALESCE(NEW.venda_id, OLD.venda_id);

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.atualizar_total_venda() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 220 (class 1259 OID 57834)
-- Name: categoria; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categoria (
    id integer NOT NULL,
    nome character varying(30) NOT NULL,
    descricao text
);


ALTER TABLE public.categoria OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 57833)
-- Name: categoria_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categoria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categoria_id_seq OWNER TO postgres;

--
-- TOC entry 5082 (class 0 OID 0)
-- Dependencies: 219
-- Name: categoria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categoria_id_seq OWNED BY public.categoria.id;


--
-- TOC entry 224 (class 1259 OID 57864)
-- Name: estoque; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.estoque (
    id integer NOT NULL,
    quantidade integer,
    estoque_minimo integer,
    ultima_atualizacao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    produto_id integer,
    CONSTRAINT estoque_quantidade_check CHECK ((quantidade >= 0))
);


ALTER TABLE public.estoque OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 57863)
-- Name: estoque_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.estoque_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.estoque_id_seq OWNER TO postgres;

--
-- TOC entry 5083 (class 0 OID 0)
-- Dependencies: 223
-- Name: estoque_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.estoque_id_seq OWNED BY public.estoque.id;


--
-- TOC entry 226 (class 1259 OID 57881)
-- Name: historico_preco; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.historico_preco (
    id integer NOT NULL,
    preco numeric(10,2) NOT NULL,
    data_inicio timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    motivo text,
    produto_id integer
);


ALTER TABLE public.historico_preco OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 57880)
-- Name: historico_preco_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.historico_preco_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.historico_preco_id_seq OWNER TO postgres;

--
-- TOC entry 5084 (class 0 OID 0)
-- Dependencies: 225
-- Name: historico_preco_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.historico_preco_id_seq OWNED BY public.historico_preco.id;


--
-- TOC entry 230 (class 1259 OID 57907)
-- Name: item_venda; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.item_venda (
    id integer NOT NULL,
    quantidade integer NOT NULL,
    preco_unitario numeric(10,2) NOT NULL,
    venda_id integer,
    produto_id integer,
    subtotal numeric(10,2) GENERATED ALWAYS AS (((quantidade)::numeric * preco_unitario)) STORED
);


ALTER TABLE public.item_venda OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 57906)
-- Name: item_venda_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.item_venda_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_venda_id_seq OWNER TO postgres;

--
-- TOC entry 5085 (class 0 OID 0)
-- Dependencies: 229
-- Name: item_venda_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.item_venda_id_seq OWNED BY public.item_venda.id;


--
-- TOC entry 222 (class 1259 OID 57845)
-- Name: produto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.produto (
    id integer NOT NULL,
    nome character varying(30) NOT NULL,
    descricao text,
    unidade character varying(5) NOT NULL,
    categoria_id integer
);


ALTER TABLE public.produto OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 57844)
-- Name: produto_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.produto_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.produto_id_seq OWNER TO postgres;

--
-- TOC entry 5086 (class 0 OID 0)
-- Dependencies: 221
-- Name: produto_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.produto_id_seq OWNED BY public.produto.id;


--
-- TOC entry 228 (class 1259 OID 57898)
-- Name: venda; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.venda (
    id integer NOT NULL,
    total numeric(10,2),
    data_venda timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    cliente character varying(50)
);


ALTER TABLE public.venda OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 57897)
-- Name: venda_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.venda_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.venda_id_seq OWNER TO postgres;

--
-- TOC entry 5087 (class 0 OID 0)
-- Dependencies: 227
-- Name: venda_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.venda_id_seq OWNED BY public.venda.id;


--
-- TOC entry 4883 (class 2604 OID 57837)
-- Name: categoria id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria ALTER COLUMN id SET DEFAULT nextval('public.categoria_id_seq'::regclass);


--
-- TOC entry 4885 (class 2604 OID 57867)
-- Name: estoque id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estoque ALTER COLUMN id SET DEFAULT nextval('public.estoque_id_seq'::regclass);


--
-- TOC entry 4887 (class 2604 OID 57884)
-- Name: historico_preco id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historico_preco ALTER COLUMN id SET DEFAULT nextval('public.historico_preco_id_seq'::regclass);


--
-- TOC entry 4891 (class 2604 OID 57910)
-- Name: item_venda id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_venda ALTER COLUMN id SET DEFAULT nextval('public.item_venda_id_seq'::regclass);


--
-- TOC entry 4884 (class 2604 OID 57848)
-- Name: produto id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.produto ALTER COLUMN id SET DEFAULT nextval('public.produto_id_seq'::regclass);


--
-- TOC entry 4889 (class 2604 OID 57901)
-- Name: venda id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venda ALTER COLUMN id SET DEFAULT nextval('public.venda_id_seq'::regclass);


--
-- TOC entry 5065 (class 0 OID 57834)
-- Dependencies: 220
-- Data for Name: categoria; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.categoria VALUES (1, 'Laticínios', 'Produtos derivados do leite');
INSERT INTO public.categoria VALUES (2, 'Bebidas', 'Bebidas em geral');
INSERT INTO public.categoria VALUES (3, 'Hortifruti', 'Frutas, legumes e verduras');
INSERT INTO public.categoria VALUES (4, 'Higiene', 'Produtos de higiene pessoal');


--
-- TOC entry 5069 (class 0 OID 57864)
-- Dependencies: 224
-- Data for Name: estoque; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.estoque VALUES (1, 43, 10, '2026-03-26 15:08:58.403363', 1);
INSERT INTO public.estoque VALUES (2, 27, 5, '2026-03-26 15:08:58.403363', 2);
INSERT INTO public.estoque VALUES (3, 94, 20, '2026-03-26 15:08:58.403363', 3);
INSERT INTO public.estoque VALUES (4, 78, 15, '2026-03-26 15:08:58.403363', 4);
INSERT INTO public.estoque VALUES (5, 58, 10, '2026-03-26 15:08:58.403363', 5);
INSERT INTO public.estoque VALUES (6, 21, 5, '2026-03-26 15:08:58.403363', 6);
INSERT INTO public.estoque VALUES (7, 185, 30, '2026-03-26 15:08:58.403363', 7);
INSERT INTO public.estoque VALUES (9, 36, 10, '2026-03-26 15:08:58.403363', 9);
INSERT INTO public.estoque VALUES (11, 15, 5, '2026-03-26 15:08:58.403363', 11);
INSERT INTO public.estoque VALUES (12, 10, 5, '2026-03-26 15:08:58.403363', 12);
INSERT INTO public.estoque VALUES (13, 66, 15, '2026-03-26 15:08:58.403363', 13);
INSERT INTO public.estoque VALUES (14, 41, 10, '2026-03-26 15:08:58.403363', 14);
INSERT INTO public.estoque VALUES (15, 3, 5, '2026-03-26 15:08:58.403363', 15);
INSERT INTO public.estoque VALUES (10, 17, 10, '2026-03-26 23:39:50.253379', 10);
INSERT INTO public.estoque VALUES (8, 46, 20, '2026-03-26 23:54:35.82876', 8);


--
-- TOC entry 5071 (class 0 OID 57881)
-- Dependencies: 226
-- Data for Name: historico_preco; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.historico_preco VALUES (1, 4.50, '2025-01-01 00:00:00', 'Preço inicial', 1);
INSERT INTO public.historico_preco VALUES (2, 4.99, '2025-02-01 00:00:00', 'Reajuste', 1);
INSERT INTO public.historico_preco VALUES (3, 28.90, '2025-01-01 00:00:00', 'Preço inicial', 2);
INSERT INTO public.historico_preco VALUES (4, 31.50, '2025-02-01 00:00:00', 'Reajuste', 2);
INSERT INTO public.historico_preco VALUES (5, 3.00, '2025-01-01 00:00:00', 'Preço inicial', 3);
INSERT INTO public.historico_preco VALUES (6, 3.49, '2025-02-01 00:00:00', 'Reajuste', 3);
INSERT INTO public.historico_preco VALUES (7, 7.50, '2025-01-01 00:00:00', 'Preço inicial', 4);
INSERT INTO public.historico_preco VALUES (8, 8.20, '2025-02-01 00:00:00', 'Reajuste', 4);
INSERT INTO public.historico_preco VALUES (9, 8.00, '2025-01-01 00:00:00', 'Preço inicial', 5);
INSERT INTO public.historico_preco VALUES (10, 8.99, '2025-02-01 00:00:00', 'Reajuste', 5);
INSERT INTO public.historico_preco VALUES (11, 6.00, '2025-01-01 00:00:00', 'Preço inicial', 6);
INSERT INTO public.historico_preco VALUES (12, 6.80, '2025-02-01 00:00:00', 'Reajuste', 6);
INSERT INTO public.historico_preco VALUES (13, 2.50, '2025-01-01 00:00:00', 'Preço inicial', 7);
INSERT INTO public.historico_preco VALUES (14, 2.99, '2025-02-01 00:00:00', 'Reajuste', 7);
INSERT INTO public.historico_preco VALUES (15, 4.00, '2025-01-01 00:00:00', 'Preço inicial', 8);
INSERT INTO public.historico_preco VALUES (16, 4.79, '2025-02-01 00:00:00', 'Reajuste', 8);
INSERT INTO public.historico_preco VALUES (17, 3.20, '2025-01-01 00:00:00', 'Preço inicial', 9);
INSERT INTO public.historico_preco VALUES (18, 3.80, '2025-02-01 00:00:00', 'Reajuste', 9);
INSERT INTO public.historico_preco VALUES (19, 5.00, '2025-01-01 00:00:00', 'Preço inicial', 10);
INSERT INTO public.historico_preco VALUES (20, 5.70, '2025-02-01 00:00:00', 'Reajuste', 10);
INSERT INTO public.historico_preco VALUES (21, 2.00, '2025-01-01 00:00:00', 'Preço inicial', 11);
INSERT INTO public.historico_preco VALUES (22, 2.30, '2025-02-01 00:00:00', 'Reajuste', 11);
INSERT INTO public.historico_preco VALUES (23, 6.50, '2025-01-01 00:00:00', 'Preço inicial', 12);
INSERT INTO public.historico_preco VALUES (24, 7.10, '2025-02-01 00:00:00', 'Reajuste', 12);
INSERT INTO public.historico_preco VALUES (25, 1.50, '2025-01-01 00:00:00', 'Preço inicial', 13);
INSERT INTO public.historico_preco VALUES (26, 1.80, '2025-02-01 00:00:00', 'Reajuste', 13);
INSERT INTO public.historico_preco VALUES (27, 12.00, '2025-01-01 00:00:00', 'Preço inicial', 14);
INSERT INTO public.historico_preco VALUES (28, 13.50, '2025-02-01 00:00:00', 'Reajuste', 14);
INSERT INTO public.historico_preco VALUES (29, 4.00, '2025-01-01 00:00:00', 'Preço inicial', 15);
INSERT INTO public.historico_preco VALUES (30, 4.60, '2025-02-01 00:00:00', 'Reajuste', 15);


--
-- TOC entry 5075 (class 0 OID 57907)
-- Dependencies: 230
-- Data for Name: item_venda; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.item_venda VALUES (1, 2, 4.99, 1, 1, DEFAULT);
INSERT INTO public.item_venda VALUES (2, 1, 8.20, 1, 4, DEFAULT);
INSERT INTO public.item_venda VALUES (3, 1, 1.80, 2, 13, DEFAULT);
INSERT INTO public.item_venda VALUES (4, 1, 13.50, 2, 14, DEFAULT);
INSERT INTO public.item_venda VALUES (5, 1, 4.60, 2, 15, DEFAULT);
INSERT INTO public.item_venda VALUES (6, 3, 3.80, 3, 9, DEFAULT);
INSERT INTO public.item_venda VALUES (7, 3, 5.70, 3, 10, DEFAULT);
INSERT INTO public.item_venda VALUES (8, 2, 7.10, 3, 12, DEFAULT);
INSERT INTO public.item_venda VALUES (9, 5, 2.99, 3, 7, DEFAULT);
INSERT INTO public.item_venda VALUES (10, 10, 4.79, 3, 8, DEFAULT);
INSERT INTO public.item_venda VALUES (11, 2, 6.80, 3, 6, DEFAULT);
INSERT INTO public.item_venda VALUES (12, 2, 8.99, 4, 5, DEFAULT);
INSERT INTO public.item_venda VALUES (13, 3, 3.49, 4, 3, DEFAULT);
INSERT INTO public.item_venda VALUES (14, 1, 3.80, 4, 9, DEFAULT);
INSERT INTO public.item_venda VALUES (15, 3, 31.50, 6, 2, DEFAULT);
INSERT INTO public.item_venda VALUES (16, 2, 4.99, 6, 1, DEFAULT);
INSERT INTO public.item_venda VALUES (17, 1, 8.20, 6, 4, DEFAULT);
INSERT INTO public.item_venda VALUES (18, 3, 4.99, 7, 1, DEFAULT);
INSERT INTO public.item_venda VALUES (19, 3, 3.49, 7, 3, DEFAULT);
INSERT INTO public.item_venda VALUES (20, 3, 1.80, 8, 13, DEFAULT);
INSERT INTO public.item_venda VALUES (21, 4, 2.99, 8, 7, DEFAULT);
INSERT INTO public.item_venda VALUES (22, 4, 4.79, 8, 8, DEFAULT);
INSERT INTO public.item_venda VALUES (23, 2, 6.80, 9, 6, DEFAULT);
INSERT INTO public.item_venda VALUES (24, 6, 2.99, 9, 7, DEFAULT);
INSERT INTO public.item_venda VALUES (25, 3, 4.60, 9, 15, DEFAULT);
INSERT INTO public.item_venda VALUES (26, 3, 4.60, 5, 15, DEFAULT);
INSERT INTO public.item_venda VALUES (27, 3, 13.50, 5, 14, DEFAULT);
INSERT INTO public.item_venda VALUES (28, 5, 2.30, 10, 11, DEFAULT);
INSERT INTO public.item_venda VALUES (29, 3, 7.10, 10, 12, DEFAULT);
INSERT INTO public.item_venda VALUES (30, 3, 5.70, 10, 10, DEFAULT);
INSERT INTO public.item_venda VALUES (31, 10, 5.70, 11, 10, DEFAULT);
INSERT INTO public.item_venda VALUES (32, 1, 5.70, 11, 10, DEFAULT);
INSERT INTO public.item_venda VALUES (33, 0, 4.79, 12, 8, DEFAULT);
INSERT INTO public.item_venda VALUES (34, 10, 4.79, 12, 8, DEFAULT);
INSERT INTO public.item_venda VALUES (35, 10, 4.79, 13, 8, DEFAULT);


--
-- TOC entry 5067 (class 0 OID 57845)
-- Dependencies: 222
-- Data for Name: produto; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.produto VALUES (1, 'Leite Integral 1L', 'Leite integral longa vida', 'L', 1);
INSERT INTO public.produto VALUES (2, 'Queijo Mussarela', 'Queijo fatiado', 'KG', 1);
INSERT INTO public.produto VALUES (3, 'Iogurte Natural', 'Iogurte integral', 'UN', 1);
INSERT INTO public.produto VALUES (4, 'Manteiga 200g', 'Manteiga com sal', 'UN', 1);
INSERT INTO public.produto VALUES (5, 'Refrigerante 2L', 'Refrigerante Coca-Cola', 'UN', 2);
INSERT INTO public.produto VALUES (6, 'Suco de Laranja 1L', 'Suco natural', 'L', 2);
INSERT INTO public.produto VALUES (7, 'Água Mineral 500ml', 'Água sem gás', 'UN', 2);
INSERT INTO public.produto VALUES (8, 'Cerveja Lata 350ml', 'Cerveja duplo malte brahma', 'UN', 2);
INSERT INTO public.produto VALUES (9, 'Banana Prata', 'Banana fresca', 'KG', 3);
INSERT INTO public.produto VALUES (10, 'Maçã', 'Maçã vermelha', 'KG', 3);
INSERT INTO public.produto VALUES (11, 'Alface', 'Alface crespa', 'UN', 3);
INSERT INTO public.produto VALUES (12, 'Tomate', 'Tomate vermelho', 'KG', 3);
INSERT INTO public.produto VALUES (13, 'Sabonete', 'Sabonete neutro', 'UN', 4);
INSERT INTO public.produto VALUES (14, 'Shampoo 400ml', 'Shampoo hidratante', 'UN', 4);
INSERT INTO public.produto VALUES (15, 'Pasta de Dente', 'Creme dental', 'UN', 4);


--
-- TOC entry 5073 (class 0 OID 57898)
-- Dependencies: 228
-- Data for Name: venda; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.venda VALUES (1, 18.18, '2025-02-05 10:00:00', 'João');
INSERT INTO public.venda VALUES (2, 19.90, '2025-02-06 11:30:00', 'Maria');
INSERT INTO public.venda VALUES (3, 119.15, '2025-02-07 14:00:00', 'Carlos');
INSERT INTO public.venda VALUES (4, 32.25, '2025-02-08 16:20:00', 'Ana');
INSERT INTO public.venda VALUES (6, 112.68, '2025-02-10 09:15:00', 'Lucas');
INSERT INTO public.venda VALUES (7, 25.44, '2025-02-11 12:00:00', 'Juliana');
INSERT INTO public.venda VALUES (8, 36.52, '2025-02-12 13:10:00', 'Fernanda');
INSERT INTO public.venda VALUES (9, 45.34, '2025-02-13 15:40:00', 'Ricardo');
INSERT INTO public.venda VALUES (5, 54.30, '2025-02-09 18:45:00', 'Pedro');
INSERT INTO public.venda VALUES (10, 49.90, '2025-02-14 17:55:00', 'Patrícia');
INSERT INTO public.venda VALUES (11, 62.70, '2026-03-26 23:33:03.339845', 'Matheus');
INSERT INTO public.venda VALUES (12, 47.90, '2026-03-26 23:40:51.865982', 'Kayk');
INSERT INTO public.venda VALUES (13, 47.90, '2026-03-26 23:53:41.616957', 'Kauan');


--
-- TOC entry 5088 (class 0 OID 0)
-- Dependencies: 219
-- Name: categoria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categoria_id_seq', 4, true);


--
-- TOC entry 5089 (class 0 OID 0)
-- Dependencies: 223
-- Name: estoque_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.estoque_id_seq', 15, true);


--
-- TOC entry 5090 (class 0 OID 0)
-- Dependencies: 225
-- Name: historico_preco_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.historico_preco_id_seq', 30, true);


--
-- TOC entry 5091 (class 0 OID 0)
-- Dependencies: 229
-- Name: item_venda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.item_venda_id_seq', 35, true);


--
-- TOC entry 5092 (class 0 OID 0)
-- Dependencies: 221
-- Name: produto_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.produto_id_seq', 15, true);


--
-- TOC entry 5093 (class 0 OID 0)
-- Dependencies: 227
-- Name: venda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.venda_id_seq', 13, true);


--
-- TOC entry 4895 (class 2606 OID 57843)
-- Name: categoria categoria_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT categoria_pkey PRIMARY KEY (id);


--
-- TOC entry 4901 (class 2606 OID 57872)
-- Name: estoque estoque_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estoque
    ADD CONSTRAINT estoque_pkey PRIMARY KEY (id);


--
-- TOC entry 4903 (class 2606 OID 57874)
-- Name: estoque estoque_produto_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estoque
    ADD CONSTRAINT estoque_produto_id_key UNIQUE (produto_id);


--
-- TOC entry 4905 (class 2606 OID 57891)
-- Name: historico_preco historico_preco_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historico_preco
    ADD CONSTRAINT historico_preco_pkey PRIMARY KEY (id);


--
-- TOC entry 4909 (class 2606 OID 57916)
-- Name: item_venda item_venda_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_venda
    ADD CONSTRAINT item_venda_pkey PRIMARY KEY (id);


--
-- TOC entry 4897 (class 2606 OID 57857)
-- Name: produto produto_nome_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.produto
    ADD CONSTRAINT produto_nome_key UNIQUE (nome);


--
-- TOC entry 4899 (class 2606 OID 57855)
-- Name: produto produto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.produto
    ADD CONSTRAINT produto_pkey PRIMARY KEY (id);


--
-- TOC entry 4907 (class 2606 OID 57905)
-- Name: venda venda_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venda
    ADD CONSTRAINT venda_pkey PRIMARY KEY (id);


--
-- TOC entry 4915 (class 2620 OID 57936)
-- Name: item_venda atualizar_estoque; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER atualizar_estoque AFTER INSERT ON public.item_venda FOR EACH ROW EXECUTE FUNCTION public.atualizar_estoque();


--
-- TOC entry 4916 (class 2620 OID 57933)
-- Name: item_venda atualizar_total; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER atualizar_total AFTER INSERT OR DELETE OR UPDATE ON public.item_venda FOR EACH ROW EXECUTE FUNCTION public.atualizar_total_venda();


--
-- TOC entry 4911 (class 2606 OID 57875)
-- Name: estoque fk_estoque_produto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estoque
    ADD CONSTRAINT fk_estoque_produto FOREIGN KEY (produto_id) REFERENCES public.produto(id) ON DELETE RESTRICT;


--
-- TOC entry 4912 (class 2606 OID 57892)
-- Name: historico_preco fk_historico_produto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historico_preco
    ADD CONSTRAINT fk_historico_produto FOREIGN KEY (produto_id) REFERENCES public.produto(id) ON DELETE RESTRICT;


--
-- TOC entry 4913 (class 2606 OID 57922)
-- Name: item_venda fk_item_produto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_venda
    ADD CONSTRAINT fk_item_produto FOREIGN KEY (produto_id) REFERENCES public.produto(id) ON DELETE RESTRICT;


--
-- TOC entry 4914 (class 2606 OID 57917)
-- Name: item_venda fk_item_venda; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_venda
    ADD CONSTRAINT fk_item_venda FOREIGN KEY (venda_id) REFERENCES public.venda(id) ON DELETE RESTRICT;


--
-- TOC entry 4910 (class 2606 OID 57858)
-- Name: produto fk_produto_categoria; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.produto
    ADD CONSTRAINT fk_produto_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id) ON DELETE RESTRICT;


-- Completed on 2026-03-27 00:11:48

--
-- PostgreSQL database dump complete
--

\unrestrict mEZX38nmGp7xhFYQKJZOEtY0VYwOucgN3dZdVpydbzVgkMabddo2uFjNjpap3pB

