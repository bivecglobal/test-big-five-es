# ==============================================================================
# CALIFICADOR OFICIAL EN R — TEST DE PERSONALIDAD BIG FIVE (BF-ES / IPIP-NEO-120)
# BIVEC Open Lab · https://somosbivec.com/test-big-five-es/ · DOI: https://doi.org/10.5281/zenodo.25072172
# Autor: Jaime Alexander Imbaquingo Castro (2026) · ORCID: 0009-0001-3526-946X
# Licencia del código: MIT · Manual y baremos BF-ES: CC BY-SA 4.0 · Reactivos IPIP-NEO-120: dominio público (CC0 1.0)
# ==============================================================================
# USO RAPIDO (100 % R Base, sin paquetes externos obligatorios):
#   source("BF-ES_Calificador_R.R")
#   datos <- read.csv("mis_respuestas.csv", check.names = FALSE)
#   res   <- calificar_bfes(datos, baremo = "general") # o "varones" / "mujeres"
#   write.csv(res, "bfes_calificado.csv", row.names = FALSE)
#
# REQUISITO DE ENTRADA:
#   Data frame con 120 columnas nombradas i1, i2, ..., i120 (valores enteros 1 a 5;
#   valores fuera de 1..5 o vacios se tratan como NA). Cualquier columna extra
#   (ID, edad, sexo, grupo) se conserva intacta en el resultado.
# ==============================================================================

BFES_NEG_ITEMS <- c(
  9, 19, 24, 30, 39, 40, 48, 49, 51, 53, 54, 60, 62, 67, 68, 69, 70, 73, 74, 75,
  78, 79, 80, 81, 83, 84, 85, 88, 89, 90, 92, 94, 96, 97, 98, 99, 100, 101, 102,
  103, 104, 105, 106, 107, 108, 109, 110, 111, 113, 114, 115, 116, 118, 119, 120
)

BFES_FACETS <- list(
  N1_Ansiedad          = c(1, 31, 61, 91),
  N2_Enojo             = c(6, 36, 66, 96),
  N3_Depresion         = c(11, 41, 71, 101),
  N4_Autoconsciencia   = c(16, 46, 76, 106),
  N5_Inmoderacion      = c(21, 51, 81, 111),
  N6_Vulnerabilidad    = c(26, 56, 86, 116),
  E1_Cordialidad       = c(2, 32, 62, 92),
  E2_Gregarismo        = c(7, 37, 67, 97),
  E3_Asertividad       = c(12, 42, 72, 102),
  E4_NivelActividad    = c(17, 47, 77, 107),
  E5_BusquedaEmociones = c(22, 52, 82, 112),
  E6_Alegria           = c(27, 57, 87, 117),
  O1_Imaginacion       = c(3, 33, 63, 93),
  O2_InteresesArtist   = c(8, 38, 68, 98),
  O3_Emocionalidad     = c(13, 43, 73, 103),
  O4_Aventura          = c(18, 48, 78, 108),
  O5_Intelecto         = c(23, 53, 83, 113),
  O6_Liberalismo       = c(28, 58, 88, 118),
  A1_Confianza         = c(4, 34, 64, 94),
  A2_Moralidad         = c(9, 39, 69, 99),
  A3_Altruismo         = c(14, 44, 74, 104),
  A4_Cooperacion       = c(19, 49, 79, 109),
  A5_Modestia          = c(24, 54, 84, 114),
  A6_Empatia           = c(29, 59, 89, 119),
  C1_Autoeficacia      = c(5, 35, 65, 95),
  C2_Orden             = c(10, 40, 70, 100),
  C3_SentidoDeber      = c(15, 45, 75, 105),
  C4_OrientacionLogro  = c(20, 50, 80, 110),
  C5_Autodisciplina    = c(25, 55, 85, 115),
  C6_Cautela           = c(30, 60, 90, 120)
)

# Baremos operativos BF-ES v1.3.0 (N = 2.518 en 15 paises)
BFES_NORMS <- list(
  general = list(
    N = c(mean = 64.27, sd = 14.42),
    E = c(mean = 83.42, sd = 13.09),
    O = c(mean = 86.62, sd = 11.17),
    A = c(mean = 87.25, sd = 11.65),
    C = c(mean = 88.23, sd = 13.73)
  ),
  varones = list(
    N = c(mean = 61.91, sd = 13.79),
    E = c(mean = 83.07, sd = 13.08),
    O = c(mean = 85.55, sd = 11.24),
    A = c(mean = 85.37, sd = 11.57),
    C = c(mean = 87.77, sd = 13.84)
  ),
  mujeres = list(
    N = c(mean = 67.03, sd = 14.67),
    E = c(mean = 83.82, sd = 13.10),
    O = c(mean = 87.87, sd = 10.96),
    A = c(mean = 89.44, sd = 11.35),
    C = c(mean = 88.77, sd = 13.58)
  )
)

.bfes_longstring <- function(vec) {
  v <- vec[!is.na(vec)]
  if (length(v) == 0L) return(NA_integer_)
  max(rle(v)$lengths)
}

.bfes_prorate_sum <- function(mat, min_valid, k_total) {
  n_valid <- rowSums(!is.na(mat))
  means <- rowMeans(mat, na.rm = TRUE)
  out <- round(means * k_total)
  out[n_valid < min_valid] <- NA_real_
  out
}

calificar_bfes <- function(df, baremo = c("general", "varones", "mujeres")) {
  baremo <- match.arg(baremo)
  norm <- BFES_NORMS[[baremo]]
  item_cols <- paste0("i", 1:120)
  faltantes <- setdiff(item_cols, names(df))
  if (length(faltantes) > 0L) {
    stop("Faltan columnas de reactivos (i1..i120): ", paste(head(faltantes, 10), collapse = ", "))
  }

  # Matriz numerica cruda (limpia valores fuera de 1..5 como NA)
  raw_mat <- as.matrix(sapply(item_cols, function(col) suppressWarnings(as.numeric(df[[col]]))))
  if (nrow(df) == 1L) raw_mat <- matrix(raw_mat, nrow = 1L, dimnames = list(NULL, item_cols))
  raw_mat[!is.na(raw_mat) & (raw_mat < 1 | raw_mat > 5)] <- NA_real_

  # Paso 1 y 2: Inversion de los 55 items negativos (6 - respuesta)
  proc_mat <- raw_mat
  proc_mat[, BFES_NEG_ITEMS] <- 6 - raw_mat[, BFES_NEG_ITEMS]

  out <- df

  # Paso 3: 30 Facetas primarias (rango 4-20; prorratea si falta max. 1 item)
  facet_df <- as.data.frame(lapply(BFES_FACETS, function(idx) {
    .bfes_prorate_sum(proc_mat[, idx, drop = FALSE], min_valid = 3L, k_total = 4L)
  }))
  out <- cbind(out, facet_df)

  # Paso 4: 5 Macrodominios (rango 24-120; prorratea si falta max. 1 faceta)
  dom_map <- list(
    PD_N_Neuroticismo    = names(BFES_FACETS)[1:6],
    PD_E_Extraversion    = names(BFES_FACETS)[7:12],
    PD_O_Apertura        = names(BFES_FACETS)[13:18],
    PD_A_Amabilidad      = names(BFES_FACETS)[19:24],
    PD_C_Responsabilidad = names(BFES_FACETS)[25:30]
  )
  for (d_name in names(dom_map)) {
    out[[d_name]] <- .bfes_prorate_sum(as.matrix(facet_df[, dom_map[[d_name]], drop = FALSE]), min_valid = 5L, k_total = 6L)
  }

  # Paso 5: POMP (0-100 %) y Puntuaciones T (Media = 50, DE = 10)
  out$POMP_N <- round(((out$PD_N_Neuroticismo - 24) / 96) * 100, 2)
  out$POMP_E <- round(((out$PD_E_Extraversion - 24) / 96) * 100, 2)
  out$POMP_O <- round(((out$PD_O_Apertura - 24) / 96) * 100, 2)
  out$POMP_A <- round(((out$PD_A_Amabilidad - 24) / 96) * 100, 2)
  out$POMP_C <- round(((out$PD_C_Responsabilidad - 24) / 96) * 100, 2)

  out$T_N <- round(50 + 10 * ((out$PD_N_Neuroticismo - norm$N["mean"]) / norm$N["sd"]), 2)
  out$T_E <- round(50 + 10 * ((out$PD_E_Extraversion - norm$E["mean"]) / norm$E["sd"]), 2)
  out$T_O <- round(50 + 10 * ((out$PD_O_Apertura - norm$O["mean"]) / norm$O["sd"]), 2)
  out$T_A <- round(50 + 10 * ((out$PD_A_Amabilidad - norm$A["mean"]) / norm$A["sd"]), 2)
  out$T_C <- round(50 + 10 * ((out$PD_C_Responsabilidad - norm$C["mean"]) / norm$C["sd"]), 2)

  # Paso 6: Indicadores de calidad de respuesta (LongString, IRV, omisiones)
  out$Total_Omisiones <- rowSums(is.na(raw_mat))
  out$LongString <- apply(raw_mat, 1L, .bfes_longstring)
  out$IRV_VarianzaIntraSujeto <- round(apply(raw_mat, 1L, stats::sd, na.rm = TRUE), 3)
  out$Validez_Protocolo <- ifelse(
    out$Total_Omisiones <= 10 &
      !is.na(out$LongString) & out$LongString <= 15 &
      !is.na(out$IRV_VarianzaIntraSujeto) &
      out$IRV_VarianzaIntraSujeto >= 0.25 & out$IRV_VarianzaIntraSujeto <= 1.60,
    "Conforme",
    "Revisar"
  )

  out
}

# ------------------------------------------------------------------------------
# OPCIONAL: Consistencia interna (alfa de Cronbach y omega de McDonald) con 'psych'
#   if (requireNamespace("psych", quietly = TRUE)) {
#     proc <- datos[, paste0("i", 1:120)]
#     proc[, BFES_NEG_ITEMS] <- 6 - proc[, BFES_NEG_ITEMS]
#     psych::alpha(proc[, seq(1, 116, by = 5)])  # Neuroticismo (24 items)
#   }
# ------------------------------------------------------------------------------
