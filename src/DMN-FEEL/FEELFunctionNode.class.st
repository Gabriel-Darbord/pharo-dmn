"
I am a function that is written in an expression.

	(FEELParser on: 'function(a: number, b) a + b') expression

Instance Variables
	parameters: the names
	types: the types, in the same order
	body: a FEELNode, or nil for a function in Java or PMML, which I never run
"
Class {
	#name : 'FEELFunctionNode',
	#superclass : 'FEELNode',
	#instVars : [
		'parameters',
		'types',
		'body'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELFunctionNode >> body [

	^ body
]

{ #category : 'accessing' }
FEELFunctionNode >> children [

	^ body ifNil: [ #(  ) ] ifNotNil: [ { body } ]
]

{ #category : 'evaluating' }
FEELFunctionNode >> evaluateIn: aFEELScope [
	"A function outside of FEEL is never called: a model could run anything with it."

	body ifNil: [ FEELFailure signal: 'A function that is external to FEEL is not run' ].
	^ (FEELClosure new
		   setName: nil
		   parameters: parameters
		   types: types
		   resultType: FEELType any) setBody: body scope: aFEELScope
]

{ #category : 'accessing' }
FEELFunctionNode >> parameters [

	^ parameters
]

{ #category : 'initialization' }
FEELFunctionNode >> setParameters: someNames types: someTypes body: aNode [

	parameters := someNames.
	types := someTypes.
	body := aNode
]

{ #category : 'accessing' }
FEELFunctionNode >> staticType [

	^ FEELType functionFrom: types to: (body ifNil: [ FEELType any ] ifNotNil: [ body staticType ])
]
