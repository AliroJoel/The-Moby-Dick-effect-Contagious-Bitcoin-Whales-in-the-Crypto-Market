install.packages("zoo")
install.packages("ConnectednessApproach")
install.packages("Matrix", type = "source")
if (!require(openxlsx)) install.packages("openxlsx")

# Cargar el paquete
library(openxlsx)
library (zoo)
library(ConnectednessApproach)

RETORNOS <- read_excel("Downloads/VERSIÓN 3/DATA/RETORNOS.xlsx")

#Cargar data
mydata=desconocido_desconocido

mydata <- mydata[, c("Date", "Bitcoin", "Ethereum", "XRP", "BNB", "Solana",
                            "Cardano", "Dogecoin", "TRON", "Hedera", "Chainlink",
                            "Avalanche", "Stellar", "Litecoin", "Uniswap",
                            "Bitcoin_Cash", "c_cc")]

#Extraer Fecha
DATE=mydata$Date

#Eliminar fecha de la data original
mydata=mydata[,-1]

myzoo=zoo(mydata,order.by = DATE)

# Elimina las filas que tengan NA o Inf en cualquier columna
myzoo_clean <- myzoo[complete.cases(myzoo) & apply(myzoo, 1, function(x) all(is.finite(x))), ]


# Definir tus datos y ajustar el modelo TVP-VAR usando ConnectednessApproach
dca = ConnectednessApproach(
  myzoo_clean,                     # Tus datos en formato 'zoo'
  nlag = 1,                  # Número de rezagos
  nfore = 24,                # Horizonte de pronóstico
  window.size = 100,         # Tamaño de la ventana
  model = "TVP-VAR",         # Especificar modelo TVP-VAR
  connectedness = "Time",    # Conectividad en el tiempo
  VAR_config = list(
    TVPVAR = list(
      kappa1 = 0.99,         # Parámetro de suavizado para el primer momento
      kappa2 = 0.96,         # Parámetro de suavizado para el segundo momento
      prior = "BayesPrior"   # Especificar el tipo de prior
    )
  )
)

# Mostrar la tabla de resultados de conectividad
dca$TABLE









tci_series <- dca$TCI

# Crear un data frame usando el índice original de tci_series como columna fecha
tci_df <- data.frame(
  TCI = coredata(tci_series)  # Extraer los valores del TCI
)

tci_df$Index <- rownames(tci_df)

# Exportar el data frame a un archivo Excel con el índice como columna
write.xlsx(tci_df, file = "Data_TCI_100_30.xlsx", sheetName = "TCI_Series", rowNames = FALSE)

# Mensaje de confirmación
cat("El archivo TCI_Data.xlsx ha sido guardado en tu directorio de trabajo.")





#QVAR
dyc <- ConnectednessApproach(
  myzoo,
  nlag = 1,
  nfore = 7,
  window.size = 150, #definir
  corrected = FALSE,
  model = "QVAR",
  connectedness = "Time",
  VAR_config = list(QVAR = list(tau = 0.25)),
)


dyc$TABLE

PlotNetwork(dyc, threshold=0.01)

PlotTCI(dyc)

tci_series <- dyc$TCI


# Crear un data frame usando el índice original de tci_series como columna fecha
tci_df <- data.frame(
  TCI = coredata(tci_series)  # Extraer los valores del TCI
)

tci_df$Index <- rownames(tci_df)

# Exportar el data frame a un archivo Excel con el índice como columna
write.xlsx(tci_df, file = "QVAR__25_7.xlsx", sheetName = "TCI_Series", rowNames = FALSE)

# Mensaje de confirmación
cat("El archivo TCI_Data.xlsx ha sido guardado en tu directorio de trabajo.")



#TVP VAR

# Definir tus datos y ajustar el modelo TVP-VAR usando ConnectednessApproach
dca = ConnectednessApproach(
  myzoo,                     # Tus datos en formato 'zoo'
  nlag = 1,                  # Número de rezagos
  nfore = 2,                # Horizonte de pronóstico
  window.size = 100,         # Tamaño de la ventana
  model = "TVP-VAR",         # Especificar modelo TVP-VAR
  connectedness = "Time",    # Conectividad en el tiempo
  VAR_config = list(
    TVPVAR = list(
      kappa1 = 0.99,         # Parámetro de suavizado para el primer momento
      kappa2 = 0.96,         # Parámetro de suavizado para el segundo momento
      prior = "BayesPrior"   # Especificar el tipo de prior
    )
  )
)

# Mostrar la tabla de resultados de conectividad
dca$TABLE

# Graficar la red de conectividad y la conectividad total
PlotNetwork(dca, threshold=0.01)
PlotTCI(dca)

# Extraer y exportar la serie de conectividad total (TCI) a Excel
tci_series <- dca$TCI

# Crear un data frame con la serie TCI
tci_df <- data.frame(
  TCI = coredata(tci_series)  # Extraer los valores del TCI
)
tci_df$Index <- rownames(tci_df)

# Exportar el data frame a un archivo Excel
write.xlsx(tci_df, file = "Data_TCI_TVPVAR3.xlsx", sheetName = "TCI_Series", rowNames = FALSE)

# Mensaje de confirmación
cat("El archivo Data_TCI_TVPVAR.xlsx ha sido guardado en tu directorio de trabajo.")
