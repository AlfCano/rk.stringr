// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    var string_vec = getValue('detect_string');
    var pattern = getValue('detect_pattern');
    var operation = getValue('detect_func');
    echo('preview_data <- as.data.frame(' + operation + '(string=' + string_vec + ', pattern="' + pattern + '"))\n');
  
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

    var string_vec = getValue('detect_string');
    var pattern = getValue('detect_pattern');
    var operation = getValue('detect_func');
    echo('stringr.detected <- ' + operation + '(string=' + string_vec + ', pattern="' + pattern + '")\n');
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Detect & Locate Matches results")).print();	
	}
    var save_name = getValue('detect_save.objectname');
    if(getValue('detect_save.active')){
      echo('rk.header("Detection result saved as: ' + save_name + '", level=3)\n');
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var detectSave = getValue("detect_save");
		var detectSaveActive = getValue("detect_save.active");
		var detectSaveParent = getValue("detect_save.parent");
		// assign object to chosen environment
		if(detectSaveActive) {
			echo(".GlobalEnv$" + detectSave + " <- stringr.detected\n");
		}	
	}

}

