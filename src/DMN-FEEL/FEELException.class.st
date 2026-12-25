"
I am the superclass of the errors that the expressions of FEEL give to the program.

	[ FEEL evaluate: '1 +' ] on: FEELException do: [ :error | error messageText ]
"
Class {
	#name : 'FEELException',
	#superclass : 'Error',
	#category : 'DMN-FEEL-Exceptions',
	#package : 'DMN-FEEL',
	#tag : 'Exceptions'
}
