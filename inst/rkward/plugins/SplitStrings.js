// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
          var string_vec = getValue('split_string');
          var op = getValue('split_func');
          var command = 'preview_data <- as.data.frame(' + op + '(string=' + string_vec + ', pattern="' + getValue('split_pattern') + '"';
          if (op == 'str_split_fixed') {
            command += ', n=' + getValue('split_n_pieces');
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

          var string_vec = getValue('split_string');
          var op = getValue('split_func');
          var command = 'stringr.split <- ' + op + '(string=' + string_vec + ', pattern="' + getValue('split_pattern') + '"';
          if (op == 'str_split_fixed') {
            command += ', n=' + getValue('split_n_pieces');
          }
          command += ')';
          echo(command + '\n');
        
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Split Strings results")).print();	
	}
          var save_name = getValue('split_save.objectname');
          if(getValue('split_save.active')){
            echo('rk.header("Split result saved as: ' + save_name + '", level=3)\n');
          }
        
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var splitSave = getValue("split_save");
		var splitSaveActive = getValue("split_save.active");
		var splitSaveParent = getValue("split_save.parent");
		// assign object to chosen environment
		if(splitSaveActive) {
			echo(".GlobalEnv$" + splitSave + " <- stringr.split\n");
		}	
	}

}

