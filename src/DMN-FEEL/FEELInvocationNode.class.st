"
I am a call of a function, with the arguments in their order or with their names.

	(FEELParser on: 'substring(string: ""abc"", start position: 2)') expression

Instance Variables
	function: a FEELNode
	arguments: an Array of FEELNode
	names: an Array with the names of the arguments, or nil
"
Class {
	#name : 'FEELInvocationNode',
	#superclass : 'FEELNode',
	#instVars : [
		'function',
		'arguments',
		'names'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'analysis' }
FEELInvocationNode >> addConstantsTo: anAxis [
	"The function not turns a condition around."

	(function isVariable and: [ function name = 'not' and: [ arguments size = 1 ] ]) ifFalse: [ ^ super addConstantsTo: anAxis ].
	^ arguments first addConstantsTo: anAxis
]

{ #category : 'accessing' }
FEELInvocationNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
FEELInvocationNode >> children [

	^ { function } , arguments
]

{ #category : 'evaluating' }
FEELInvocationNode >> evaluateIn: aFEELScope [

	| called values |
	called := self functionIn: aFEELScope.
	values := arguments collect: [ :each | each valueIn: aFEELScope ].
	^ names
		  ifNil: [ called valueWithArguments: values in: aFEELScope run ]
		  ifNotNil: [ called valueWithArguments: values names: names in: aFEELScope run ]
]

{ #category : 'accessing' }
FEELInvocationNode >> function [

	^ function
]

{ #category : 'private' }
FEELInvocationNode >> functionIn: aFEELScope [
	"Where a variable has the name of a function of FEEL, as date often does, the function is still in reach."

	| value |
	value := function valueIn: aFEELScope.
	value feelType isFunction ifTrue: [ ^ value ].
	function isVariable ifTrue: [ (FEELLibrary functionNamed: function name) ifNotNil: [ :found | ^ found ] ].
	^ FEELFailure signal: function text trimBoth , ' is no function'
]

{ #category : 'analysis' }
FEELInvocationNode >> isConstant [

	^ self isPlainValue
]

{ #category : 'testing' }
FEELInvocationNode >> isPlainValue [
	"The functions that make a date, a time or a duration from a text."

	^ function isVariable and: [
			  (#( 'date' 'time' 'date and time' 'duration' ) includes: function name) and: [
				  arguments allSatisfy: [ :each | each isPlainValue ] ] ]
]

{ #category : 'accessing' }
FEELInvocationNode >> names [

	^ names
]

{ #category : 'initialization' }
FEELInvocationNode >> setFunction: aNode arguments: someNodes names: someNames [

	function := aNode.
	arguments := someNodes.
	names := someNames
]

{ #category : 'accessing' }
FEELInvocationNode >> staticType [

	^ function staticType resultType
]
