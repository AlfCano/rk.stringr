// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!



function preprocess(is_preview){
	// add requirements etc. here
	echo("require(stringr)\n");
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

          var string_vec = getValue('subset_string');
          var op = getValue('subset_func');
          var command = 'stringr.subset <- ' + op + '(string=' + string_vec;
          if (op == 'str_sub') {
            command += ', start=' + getValue('subset_start') + ', end=' + getValue('subset_end');
          } else {
            command += ', pattern="' + getValue('subset_pattern') + '"';
          }
          command += ')';
          echo(command + '\n');
        
}

function printout(is_preview){
	// printout the results
	new Header(i18n("ExtractStrings results")).print();

          var save_name = getValue('subset_save.objectname');
          if(getValue('subset_save.active')){
            echo('rk.header("Extraction result saved as: ' + save_name + '", level=3)\n');
          }
        
	//// save result object
	// read in saveobject variables
	var subsetSave = getValue("subset_save");
	var subsetSaveActive = getValue("subset_save.active");
	var subsetSaveParent = getValue("subset_save.parent");
	// assign object to chosen environment
	if(subsetSaveActive) {
		echo(".GlobalEnv$" + subsetSave + " <- stringr.subset\n");
	}

}

