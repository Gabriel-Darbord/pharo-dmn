"
I am input data: a value that the caller gives.

	model inputs
"
Class {
	#name : 'DMNInput',
	#superclass : 'DMNNode',
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNInput class >> kind [

	^ 'input data'
]

{ #category : 'testing' }
DMNInput >> isInput [

	^ true
]

{ #category : 'evaluating' }
DMNInput >> valueIn: aDMNRun [
	"The caller gives my value. I come here only when nobody did."

	aDMNRun addProblem: (FEELProblem text: 'The input has no value').
	^ nil
]
