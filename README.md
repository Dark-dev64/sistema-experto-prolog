# Sistema Experto de Diagnostico Medico
## con Razonamiento Basado en Incertidumbre (Modelo MYCIN)
+==================================================+
|| SISTEMA EXPERTO DE DIAGNOSTICO MEDICO ||
|| con Razonamiento Basado en Incertidumbre ||
+==================================================+

---

## Instalacion de SWI-Prolog

### Windows (10/11)

#### Paso 1: Descargar SWI-Prolog
- Visite el sitio oficial: **https://www.swi-prolog.org/download/stable**
- Descargue la version estable mas reciente para Windows:
  - `swipl-latest-x64.exe` (para Windows 64 bits)
  - `swipl-latest-x86.exe` (para Windows 32 bits)

#### Paso 2: Instalar SWI-Prolog
1. Ejecute el instalador descargado
2. En **"Select Components"**, asegurese de seleccionar:
   - ✅ `SWI-Prolog core`
   - ✅ `Add to PATH` (IMPORTANTE - marcarlo)
   - ✅ `Associate .pl files`
3. En **"Choose Install Location"**:
   - Use la ruta por defecto: `C:\Program Files\swipl\`
4. Complete la instalacion haciendo clic en "Next" hasta finalizar

#### Paso 3: Verificar instalacion
Abra una terminal (CMD o PowerShell) y ejecute:
```cmd
swipl --version
```
Deberia ver algo como:

```
SWI-Prolog version 10.0.2 for x64-win64
```

#### Paso 4: Configurar PATH manualmente (si no se hizo automaticamente)
Si el comando swipl no funciona:

Abra Sistema > Configuracion avanzada > Variables de entorno

En Variables del sistema, busque Path y edite

Agregue: C:\Program Files\swipl\bin\

Reinicie la terminal

### Linux (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install swi-prolog
```

### macOS
```bash
brew install swi-prolog
```

---

## Estructura del Proyecto

```
sistema_experto_prolog/
  |- main.pl           <- Punto de entrada (cargar este)
  |- knowledge_base.pl <- Reglas y pesos de sintomas
  |- inference_engine.pl <- Motor de inferencia (CF MYCIN)
  |- utilities.pl      <- Historial, exportacion, recomendaciones
  |- user_interface.pl <- Menu ASCII, preguntas, visualizacion
  |- test_queries.pl   <- Pruebas unitarias
  |- README.md
```

---

## Como Ejecutar

### Opcion A - Desde la terminal (recomendado)
```bash
# Navegar al directorio del proyecto
cd C:\Users\lesca\OneDrive\Documentos\sistema_experto_prolog

# Iniciar SWI-Prolog
swipl

# Dentro de SWI-Prolog, cargar el sistema
?- [main].

# El sistema arranca automaticamente
```

### Opcion B - Carga automatica al iniciar SWI-Prolog
```bash
# Desde la terminal, cargar el sistema directamente
swipl main.pl
```

### Opcion C - Desde el interprete de SWI-Prolog (si ya esta abierto)
```prolog
?- [main].
?- start.
```

---

## Enfermedades Diagnosticadas

| Enfermedad       | Sintomas clave                          | Peso |
|------------------|-----------------------------------------|------|
| Gripe            | fiebre, tos, dolor_cabeza, cansancio    | 1.0  |
| Neumonia         | fiebre_alta, tos_productiva, dolor_pecho, dif_respirar | 1.2  |
| COVID-19         | fiebre, tos_seca, perdida_olfato, cansancio_extremo | 1.5  |
| Angina           | dolor_garganta, fiebre, manchas_garganta | 1.0  |
| Bronquitis       | tos_productiva, dificultad_respirar, cansancio | 0.9  |
| Rinitis Alergica | mocos, estornudos, picazon_ojos         | 1.0  |

---

## Como Responder las Preguntas

El sistema pregunta cada sintoma. Responda con:

```
si.      <- el sintoma ESTA presente
no.      <- el sintoma NO esta presente
quizas.  <- no esta seguro
no_se.   <- respuesta incierta (CF=0.3)
```

> **Importante:** No olvide el punto `.` al final de cada respuesta.
> No escriba el simbolo `|` - ese es el prompt de Prolog.

Ejemplo de respuestas correctas:
```prolog
¿Presenta el paciente sintoma(fiebre)? si.
¿Presenta el paciente sintoma(tos)? quizas.
¿Presenta el paciente sintoma(dolor_cabeza)? no.
```

---

## Metodo de Incertidumbre (MYCIN)

Cada regla tiene un Factor de Certeza (CF) entre 0.0 y 1.0.

```
CF_final = CF_positivos * (1 - CF_negativos) * CF_regla * Peso
```

- **CF_positivos**: minimo de los CFs de sintomas presentes (AND suave)
- **CF_negativos**: maximo de los CFs de sintomas que NO deben estar
- **CF_regla**: confianza base de la regla medica
- **Peso**: amplificador especifico de la enfermedad (ej. COVID-19 = 1.5)

> **Nota:** El CF puede superar el 100% en enfermedades con Peso > 1.0.
> Esto indica alta prioridad de atencion medica.

---

## Pruebas Unitarias

```prolog
% Cargar pruebas
?- [main], [test_queries].

% Ejecutar todas las pruebas
?- run_tests.

% Prueba especifica de explicacion
?- test_explain.

% Prueba de sintomas negativos
?- test_negativo.

% Diagnostico rapido de prueba
?- test_diagnosis.
```

---

## Comandos Disponibles (desde el interprete)

```prolog
start.                      % Iniciar el sistema con menu
diagnose(nombre).           % Diagnostico directo
restart.                    % Nuevo diagnostico rapido
show_history.               % Ver historial de la sesion
explain_last_diagnosis.     % Explicar ultimo diagnostico
compare_diseases(D1, D2).   % Comparar dos enfermedades
run_tests.                  % Ejecutar pruebas unitarias
help.                       % Mostrar ayuda
halt.                       % Salir de SWI-Prolog
```

---

## Ejemplo de Sesion Completa

```prolog
+==================================================+
||     SISTEMA EXPERTO DE DIAGNOSTICO MEDICO      ||
||     con Razonamiento Basado en Incertidumbre   ||
+==================================================+

Seleccione una opcion: 1.
Ingrese nombre del paciente: juan.

¿Presenta el paciente sintoma(fiebre)? si.
¿Presenta el paciente sintoma(perdida_olfato)? si.
¿Presenta el paciente sintoma(tos_seca)? quizas.
¿Presenta el paciente sintoma(cansancio_extremo)? si.

Analizando posibles diagnosticos...

+--------------------------------------------------+
|  COVID-19: 101% de certeza
+--------------------------------------------------+
  → AISLAMIENTO inmediato y realizar prueba COVID-19.

COVID-19 con 101.25% certeza. 
Sintomas presentes: [sintoma(fiebre),sintoma(perdida_olfato),sintoma(cansancio_extremo)]
Ausencia esperada de: []

Diagnostico guardado en historial y exportado a diagnosticos.txt
```

---

## Solucion de Problemas Comunes

### Error: Unknown procedure: start/0
**Solucion:** Cargue primero el archivo principal:
```prolog
?- [main].
```

### Error: Syntax error: Operator expected
**Solucion:** Olvido poner el punto `.` al final de la respuesta.
```prolog
% Incorrecto:
si

% Correcto:
si.
```

### Caracteres extraños (â•”, â•‘)
**Solucion:** Cambie la codificacion de la terminal:
```cmd
chcp 65001
swipl
```

### Warning: Singleton variables
**Solucion:** Es solo una advertencia, no afecta el funcionamiento. Ignorela.

### El menu no responde al presionar Enter
**Solucion:** Escriba cualquier cosa y Enter, o use la version sin pausa:
```prolog
% En main.pl, reemplace la pausa con:
start :-
    ... (codigo) ...
    show_menu.  % Sin read(_)
```

---

## Archivos Generados

| Archivo          | Contenido |
|------------------|-----------|
| diagnosticos.txt | Historial persistente de diagnosticos |
| diagnosticos.log | Log de operaciones (si se implementa) |

---

## Notas Importantes

⚠️ **Este sistema es SOLO educativo**

👨‍⚕️ **Siempre consulte con un medico profesional**

📊 **Los factores de certeza son estimaciones basadas en literatura medica**

🔬 **El modelo MYCIN es un clasico de sistemas expertos**

💾 **El historial se guarda en diagnosticos.txt en el directorio actual**