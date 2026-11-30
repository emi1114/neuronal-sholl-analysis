//Elegir carpeta donde estan las fotos .tif de maxima proyeccion
dirImage=getDirectory("Elegí el directorio de las imagenes a procesar");

//Elegir carpeta donde queres guardar los resultados
dirFinal=getDirectory("Elegí el directorio para mover las imagenes procesadas");
Files=getFileList(dirImage);
//print("lista de imagenes a analizar");

Array.print(Files);
for (i = 0; i<Files.length; i++){
	
	open(dirImage + Files[i]);
	name = File.nameWithoutExtension;
	rename("x");
	run("Duplicate...", " ");
	selectImage("x");
	selectImage("x-1");
	setOption("ScaleConversions", true);
	run("8-bit");
	run("Enhance Contrast...", "saturated=0.40 normalize");
	run("Subtract Background...", "rolling=50");
	run("Smooth");
	setAutoThreshold("Default dark no-reset");
	run("Threshold..."); 
	waitForUser("Aplicá la máscara manualmente");
	
	setOption("BlackBackground", true);
	run("Convert to Mask");
	setForegroundColor(255, 255, 255);
	setBackgroundColor(0, 0, 0);
	selectImage("x-1");
	rename("x-1");
	waitForUser("Dibujá procesos con lápiz, poné grosor de 3 y color blanco");

	run("Convert to Mask");
	run("Analyze Particles...", "size=10-Infinity show=Masks clear");
	waitForUser("Borrá mugre con círculo blanco y luego hace recta desde el centro del soma al proceso más largo");
		
	selectImage("Mask of x-1");
	saveAs("Tiff", dirFinal + name + "-Mask limpia.tif");
	run("Close All");
	
}
