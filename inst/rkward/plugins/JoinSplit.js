// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!



function preprocess(is_preview){
	// add requirements etc. here
	echo("require(stringr)\n");
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

          var string_vec = getValue('js_split_string');
          var op = getValue('js_func');
          var command = 'stringr.joined_split <- ';
          if (op == 'str_c') {
            command += op + '(' + getValue('js_str_c_input') + ')';
          } else if (op == 'str_flatten') {
            command += op + '(string=' + string_vec + ', collapse="' + getValue('js_pattern') + '")';
          } else {
            command += op + '(string=' + string_vec + ', pattern="' + getValue('js_pattern') + '"';
            if (op == 'str_split_fixed') {
              command += ', n=' + getValue('js_n_pieces');
            }
            command += ')';
          }
          echo(command + '\n');
        
}

function printout(is_preview){
	// printout the results
	new Header(i18n("JoinSplit results")).print();

          var save_name = getValue('js_save.objectname');
          if(getValue('js_save.active')){
            echo('rk.header("Join/Split result saved as: ' + save_name + '", level=3)\n');
          }
        
	//// save result object
	// read in saveobject variables
	var jsSave = getValue("js_save");
	var jsSaveActive = getValue("js_save.active");
	var jsSaveParent = getValue("js_save.parent");
	// assign object to chosen environment
	if(jsSaveActive) {
		echo(".GlobalEnv$" + jsSave + " <- stringr.joined_split\n");
	}

}

