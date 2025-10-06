// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
          var string_vec = getValue('extract_string');
          var op = getValue('extract_func');
          var command = 'preview_data <- as.data.frame(' + op + '(string=' + string_vec;
          if (op == 'str_sub') {
            command += ', start=' + getValue('extract_start') + ', end=' + getValue('extract_end');
          } else {
            command += ', pattern="' + getValue('extract_pattern') + '"';
          }
          command += '))';
          echo(command + '\n');
        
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

          var string_vec = getValue('extract_string');
          var op = getValue('extract_func');
          var command = 'stringr.extracted <- ' + op + '(string=' + string_vec;
          if (op == 'str_sub') {
            command += ', start=' + getValue('extract_start') + ', end=' + getValue('extract_end');
          } else {
            command += ', pattern="' + getValue('extract_pattern') + '"';
          }
          command += ')';
          echo(command + '\n');
        
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Extract from Strings results")).print();	
	}
          var save_name = getValue('extract_save.objectname');
          if(getValue('extract_save.active')){
            echo('rk.header("Extraction result saved as: ' + save_name + '", level=3)\n');
          }
        
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var extractSave = getValue("extract_save");
		var extractSaveActive = getValue("extract_save.active");
		var extractSaveParent = getValue("extract_save.parent");
		// assign object to chosen environment
		if(extractSaveActive) {
			echo(".GlobalEnv$" + extractSave + " <- stringr.extracted\n");
		}	
	}

}

