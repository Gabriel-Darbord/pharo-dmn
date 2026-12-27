"
I am 'and' or 'or'. They have three values: null and false is false, but null and true is null.

	(FEELParser on: 'true and null') expression
"
Class {
	#name : 'FEELLogicNode',
	#superclass : 'FEELBinaryNode',
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'analysis' }
FEELLogicNode >> addConstantsTo: anAxis [

	^ (left addConstantsTo: anAxis) and: [ right addConstantsTo: anAxis ]
]

{ #category : 'evaluating' }
FEELLogicNode >> evaluateIn: aFEELScope [
	"One value decides alone: false for 'and', true for 'or'. A value that is no boolean counts as null."

	| deciding first second |
	deciding := operator = 'or'.
	first := left valueIn: aFEELScope.
	first == deciding ifTrue: [ ^ deciding ].
	second := right valueIn: aFEELScope.
	second == deciding ifTrue: [ ^ deciding ].
	^ first == deciding not & (second == deciding not)
		  ifTrue: [ deciding not ]
		  ifFalse: [ FEELFailure signal: ('A part of the ''{1}'' is no boolean' format: { operator }) ]
]
