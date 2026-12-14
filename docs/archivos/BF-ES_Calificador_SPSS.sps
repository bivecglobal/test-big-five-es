* Encoding: UTF-8.
* ==============================================================================.
* SINTAXIS OFICIAL DE CALIFICACIÓN EN SPSS — TEST BIG FIVE (BF-ES / IPIP-NEO-120)
* Autor: Jaime Alexander Imbaquingo Castro (2026) · BIVEC Open Lab (Ecuador)
* ORCID: https://orcid.org/0009-0001-3526-946X
* DOI Oficial (Citación Obligatoria): https://doi.org/10.5281/zenodo.25072172
* Repositorio: https://github.com/bivecglobal/test-big-five-es
* ==============================================================================.
* INSTRUCCIONES:
* 1. Nombre sus 120 columnas de respuestas crudas (1 a 5) como: i1, i2, ..., i120.
* 2. Seleccione todo este texto en SPSS y presione Ejecutar (Run -> All).
* ==============================================================================.

* PASO 1: Copiar los 65 ítems directos.
DO REPEAT raw = i1 i2 i3 i4 i5 i6 i7 i8 i10 i11 i12 i13 i14 i15 i16 i17 i18 i20 i21 i22 i23 i25 i26 i27 i28 i29
                i31 i32 i33 i34 i35 i36 i37 i38 i41 i42 i43 i44 i45 i46 i47 i50 i52 i55 i56 i57 i58 i59
                i61 i63 i64 i65 i66 i71 i72 i76 i77 i82 i86 i87 i91 i93 i95 i112 i117
         /proc = p1 p2 p3 p4 p5 p6 p7 p8 p10 p11 p12 p13 p14 p15 p16 p17 p18 p20 p21 p22 p23 p25 p26 p27 p28 p29
                 p31 p32 p33 p34 p35 p36 p37 p38 p41 p42 p43 p44 p45 p46 p47 p50 p52 p55 p56 p57 p58 p59
                 p61 p63 p64 p65 p66 p71 p72 p76 p77 p82 p86 p87 p91 p93 p95 p112 p117.
  COMPUTE proc = raw.
END REPEAT.

* PASO 2: Invertir los 55 ítems negativos (6 - Respuesta).
DO REPEAT raw = i9 i19 i24 i30 i39 i40 i48 i49 i51 i53 i54 i60 i62 i67 i68 i69 i70 i73 i74 i75
                i78 i79 i80 i81 i83 i84 i85 i88 i89 i90 i92 i94 i96 i97 i98 i99 i100 i101 i102
                i103 i104 i105 i106 i107 i108 i109 i110 i111 i113 i114 i115 i116 i118 i119 i120
         /proc = p9 p19 p24 p30 p39 p40 p48 p49 p51 p53 p54 p60 p62 p67 p68 p69 p70 p73 p74 p75
                 p78 p79 p80 p81 p83 p84 p85 p88 p89 p90 p92 p94 p96 p97 p98 p99 p100 p101 p102
                 p103 p104 p105 p106 p107 p108 p109 p110 p111 p113 p114 p115 p116 p118 p119 p120.
  COMPUTE proc = 6 - raw.
END REPEAT.

* PASO 3: Sumar las 30 Facetas Primarias (rango 4-20, prorratea si falta máx. 1 ítem).
COMPUTE N1_Ansiedad          = RND(MEAN.3(p1, p31, p61, p91) * 4).
COMPUTE N2_Enojo             = RND(MEAN.3(p6, p36, p66, p96) * 4).
COMPUTE N3_Depresion         = RND(MEAN.3(p11, p41, p71, p101) * 4).
COMPUTE N4_Autoconsciencia   = RND(MEAN.3(p16, p46, p76, p106) * 4).
COMPUTE N5_Inmoderacion      = RND(MEAN.3(p21, p51, p81, p111) * 4).
COMPUTE N6_Vulnerabilidad    = RND(MEAN.3(p26, p56, p86, p116) * 4).
COMPUTE E1_Cordialidad       = RND(MEAN.3(p2, p32, p62, p92) * 4).
COMPUTE E2_Gregarismo        = RND(MEAN.3(p7, p37, p67, p97) * 4).
COMPUTE E3_Asertividad       = RND(MEAN.3(p12, p42, p72, p102) * 4).
COMPUTE E4_NivelActividad    = RND(MEAN.3(p17, p47, p77, p107) * 4).
COMPUTE E5_BusquedaEmociones = RND(MEAN.3(p22, p52, p82, p112) * 4).
COMPUTE E6_Alegria           = RND(MEAN.3(p27, p57, p87, p117) * 4).
COMPUTE O1_Imaginacion       = RND(MEAN.3(p3, p33, p63, p93) * 4).
COMPUTE O2_InteresesArtist   = RND(MEAN.3(p8, p38, p68, p98) * 4).
COMPUTE O3_Emocionalidad     = RND(MEAN.3(p13, p43, p73, p103) * 4).
COMPUTE O4_Aventura          = RND(MEAN.3(p18, p48, p78, p108) * 4).
COMPUTE O5_Intelecto         = RND(MEAN.3(p23, p53, p83, p113) * 4).
COMPUTE O6_Liberalismo       = RND(MEAN.3(p28, p58, p88, p118) * 4).
COMPUTE A1_Confianza         = RND(MEAN.3(p4, p34, p64, p94) * 4).
COMPUTE A2_Moralidad         = RND(MEAN.3(p9, p39, p69, p99) * 4).
COMPUTE A3_Altruismo         = RND(MEAN.3(p14, p44, p74, p104) * 4).
COMPUTE A4_Cooperacion       = RND(MEAN.3(p19, p49, p79, p109) * 4).
COMPUTE A5_Modestia          = RND(MEAN.3(p24, p54, p84, p114) * 4).
COMPUTE A6_Empatia           = RND(MEAN.3(p29, p59, p89, p119) * 4).
COMPUTE C1_Autoeficacia      = RND(MEAN.3(p5, p35, p65, p95) * 4).
COMPUTE C2_Orden             = RND(MEAN.3(p10, p40, p70, p100) * 4).
COMPUTE C3_SentidoDeber      = RND(MEAN.3(p15, p45, p75, p105) * 4).
COMPUTE C4_OrientacionLogro  = RND(MEAN.3(p20, p50, p80, p110) * 4).
COMPUTE C5_Autodisciplina    = RND(MEAN.3(p25, p55, p85, p115) * 4).
COMPUTE C6_Cautela           = RND(MEAN.3(p30, p60, p90, p120) * 4).

* PASO 4: Sumar los 5 Macrodominios (PD rango 24-120).
COMPUTE PD_N_Neuroticismo    = RND(MEAN.5(N1_Ansiedad, N2_Enojo, N3_Depresion, N4_Autoconsciencia, N5_Inmoderacion, N6_Vulnerabilidad) * 6).
COMPUTE PD_E_Extraversion    = RND(MEAN.5(E1_Cordialidad, E2_Gregarismo, E3_Asertividad, E4_NivelActividad, E5_BusquedaEmociones, E6_Alegria) * 6).
COMPUTE PD_O_Apertura        = RND(MEAN.5(O1_Imaginacion, O2_InteresesArtist, O3_Emocionalidad, O4_Aventura, O5_Intelecto, O6_Liberalismo) * 6).
COMPUTE PD_A_Amabilidad      = RND(MEAN.5(A1_Confianza, A2_Moralidad, A3_Altruismo, A4_Cooperacion, A5_Modestia, A6_Empatia) * 6).
COMPUTE PD_C_Responsabilidad = RND(MEAN.5(C1_Autoeficacia, C2_Orden, C3_SentidoDeber, C4_OrientacionLogro, C5_Autodisciplina, C6_Cautela) * 6).

* PASO 5: Calcular POMP (0-100%) y Puntuación T (Baremo General Unificado N = 2.518).
COMPUTE POMP_N = ((PD_N_Neuroticismo - 24) / 96) * 100.
COMPUTE POMP_E = ((PD_E_Extraversion - 24) / 96) * 100.
COMPUTE POMP_O = ((PD_O_Apertura - 24) / 96) * 100.
COMPUTE POMP_A = ((PD_A_Amabilidad - 24) / 96) * 100.
COMPUTE POMP_C = ((PD_C_Responsabilidad - 24) / 96) * 100.
COMPUTE T_N = 50 + 10 * ((PD_N_Neuroticismo - 64.27) / 14.42).
COMPUTE T_E = 50 + 10 * ((PD_E_Extraversion - 83.42) / 13.09).
COMPUTE T_O = 50 + 10 * ((PD_O_Apertura - 86.62) / 11.17).
COMPUTE T_A = 50 + 10 * ((PD_A_Amabilidad - 87.25) / 11.65).
COMPUTE T_C = 50 + 10 * ((PD_C_Responsabilidad - 88.23) / 13.73).
COMPUTE IRV_VarianzaIntraSujeto = SD(i1 TO i120).
COMPUTE Total_Omisiones = NMISS(i1 TO i120).
EXECUTE.
