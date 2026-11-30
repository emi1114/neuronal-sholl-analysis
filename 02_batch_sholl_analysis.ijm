// SHOLL ANALYSIS - BATCH PROCESSING
// Fiji / ImageJ
//
// SALIDAS:
// 1. Un Sholl-Profiles.csv por cada imagen.
// 2. Un unico Sholl-Results.csv acumulativo.
// 3. Solo permanece abierta Sholl Results.

// 1. SELECCIONAR CARPETAS


dirMasks = getDirectory("Elegí la carpeta con las máscaras");
if (dirMasks == "") exit("No se seleccionó la carpeta de máscaras.");

dirResults = getDirectory("Elegí la carpeta para guardar los resultados");
if (dirResults == "") exit("No se seleccionó la carpeta de resultados.");

if (!endsWith(dirMasks, "/")) dirMasks += "/";
if (!endsWith(dirResults, "/")) dirResults += "/";

files = getFileList(dirMasks);

print("\\Clear");
print("SHOLL ANALYSIS - BATCH PROCESSING");
print("Archivos encontrados: " + files.length);



// 2. PROCESAR IMAGENES


for (i = 0; i < files.length; i++) {

    if (endsWith(toLowerCase(files[i]), ".tif") ||
        endsWith(toLowerCase(files[i]), ".tiff")) {

        print("Procesando: " + files[i]);

        // Registrar imágenes abiertas antes del análisis
        previousImages = getList("image.titles");

        // Abrir imagen
        open(dirMasks + files[i]);

        imageName = File.nameWithoutExtension;
        rename(imageName);


        // 3. ANALISIS DE SHOLL
       
       
        escapedDir = replace(dirResults, "\\", "\\\\");
        escapedDir = replace(escapedDir, " ", "%20");

        run("Legacy: Sholl Analysis (From Image)...",
            "starting=10 ending=517.97 radius_step=10 #_samples=1 integration=Mean enclosing=1 " +
            "#_primary=10 infer fit linear polynomial=[Best fitting degree] most normalizer=Area " +
            "save directory='" + escapedDir + "' do");


        // 4. GUARDAR SHOLL-PROFILES
        // Un archivo individual por imagen.
     

        profileTitle = "";
        windowTitles = getList("window.titles");

        for (w = 0; w < windowTitles.length; w++) {

            if (endsWith(windowTitles[w], "Sholl-Profiles")) {
                profileTitle = windowTitles[w];
            }
        }

        if (profileTitle != "") {

            selectWindow(profileTitle);

            saveAs("Results",
                dirResults + imageName + "-Sholl-Profiles.csv");

            print("Perfil guardado: " + imageName);

            // Cerrar perfil individual
            run("Close");

        } else {

            print("ERROR: No se encontró Sholl-Profiles para " + imageName);
        }


    
        // 5. CERRAR IMAGENES ORIGINALES Y AUXILIARES
     
        currentImages = getList("image.titles");

        for (j = 0; j < currentImages.length; j++) {

            currentTitle = currentImages[j];

            if (!wasPreviouslyOpen(previousImages, currentTitle)) {

                selectWindow(currentTitle);
                close();
            }
        }

        print("Finalizado: " + imageName);
    }
}



// 6. GUARDAR SHOLL RESULTS
// Una sola tabla con todas las neuronas por condición al finalizar.

if (isOpen("Sholl Results")) {

    selectWindow("Sholl Results");

    saveAs("Results", dirResults + "Sholl-Results.csv");

    print("Sholl Results guardado correctamente.");

} else {

    print("ERROR: No se encontró la tabla Sholl Results.");
}


print("======================================");
print("PROCESAMIENTO FINALIZADO");
print("======================================");



// 7. FUNCION AUXILIAR

function wasPreviouslyOpen(previousImages, title) {

    for (k = 0; k < previousImages.length; k++) {

        if (previousImages[k] == title)
            return true;
    }

    return false;
}
