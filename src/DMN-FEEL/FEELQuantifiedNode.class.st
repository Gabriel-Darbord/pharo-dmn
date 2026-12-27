"
I am some ... satisfies or every ... satisfies.

	(FEELParser on: 'some x in [1, 2] satisfies x > 1') expression
"
Class {
	#name : 'FEELQuantifiedNode',
	#superclass : 'FEELIterationNode',
	#instVars : [
		'isEvery'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
FEELQuantifiedNode >> evaluateIn: aFEELScope [
	"One value decides alone: false for every, and true for some."

	| hasNull |
	hasNull := false.
	self scopesIn: aFEELScope from: 1 do: [ :scope |
			| value |
			value := body valueIn: scope.
			value == isEvery not ifTrue: [ ^ value ].
			value == isEvery ifFalse: [ hasNull := true ] ].
	^ hasNull
		  ifTrue: [ FEELFailure signal: 'The condition is no boolean for one of the values' ]
		  ifFalse: [ isEvery ]
]

{ #category : 'testing' }
FEELQuantifiedNode >> isEvery [

	^ isEvery
]

{ #category : 'initialization' }
FEELQuantifiedNode >> setIsEvery: aBoolean [

	isEvery := aBoolean
]

{ #category : 'accessing' }
FEELQuantifiedNode >> staticType [

	^ FEELType boolean
]
