// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
          var string_vec = getValue('mutate_string');
          var op = getValue('mutate_func');
          echo('preview_data <- as.data.frame(' + op + '(string=' + string_vec + '))\n');
        
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(stringr)){stop(" + i18n("Preview not available, because package stringr is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(stringr)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

          var string_vec = getValue('mutate_string');
          var op = getValue('mutate_func');
          echo('stringr.mutated <- ' + op + '(string=' + string_vec + ')\n');
        
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Mutate Strings results")).print();	
	}
          var save_name = getValue('mutate_save.objectname');
          if(getValue('mutate_save.active')){
            echo('rk.header("Mutated string saved as: ' + save_name + '", level=3)\n');
          }
        
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var mutateSave = getValue("mutate_save");
		var mutateSaveActive = getValue("mutate_save.active");
		var mutateSaveParent = getValue("mutate_save.parent");
		// assign object to chosen environment
		if(mutateSaveActive) {
			echo(".GlobalEnv$" + mutateSave + " <- stringr.mutated\n");
		}	
	}

}

