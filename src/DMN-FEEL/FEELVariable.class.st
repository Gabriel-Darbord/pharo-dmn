"
I am a name, and my value is what the scope holds under it.

	(FEELParser on: 'first name') expression name ""'first name'""
"
Class {
	#name : 'FEELVariable',
	#superclass : 'FEELNode',
	#instVars : [
		'name',
		'type'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'analysis' }
FEELVariable >> addConstantsTo: anAxis [

	^ self isInput
]

{ #category : 'evaluating' }
FEELVariable >> evaluateIn: aFEELScope [

	^ aFEELScope at: name ifAbsent: [ FEELFailure signal: 'There is no name ' , name ]
]

{ #category : 'analysis' }
FEELVariable >> isInput [

	^ name = '?'
]

{ #category : 'testing' }
FEELVariable >> isVariable [

	^ true
]

{ #category : 'accessing' }
FEELVariable >> name [

	^ name
]

{ #category : 'initialization' }
FEELVariable >> setName: aName type: aType [

	name := aName.
	type := aType
]

{ #category : 'accessing' }
FEELVariable >> staticType [

	^ type
]

{ #category : 'analysis' }
FEELVariable >> valuePath [

	^ { name }
]
