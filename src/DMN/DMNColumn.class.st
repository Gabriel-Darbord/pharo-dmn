"
I am a column of a decision table.

Instance Variables
	typeName: the name of the type of my values, or nil
	type: a FEELType
	values: the text of unary tests that my values must pass, or nil
	tests: the FEELUnaryTests of this text, or nil
"
Class {
	#name : 'DMNColumn',
	#superclass : 'DMNElement',
	#instVars : [
		'typeName',
		'type',
		'values',
		'tests'
	],
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'private' }
DMNColumn >> allow: aValue in: aFEELScope [

	(aValue isNil or: [ tests isNil or: [ (tests does: aValue matchIn: aFEELScope) == true ] ]) ifTrue: [ ^ aValue ].
	^ FEELFailure signal: ('{1} is not one of the values {2}' format: {
				   (FEELType shortTextOf: aValue).
				   values trimBoth })
]

{ #category : 'evaluating' }
DMNColumn >> check: aValue in: aFEELScope [
	"Answer the value as one of my type and of my values. Tell the run, and answer nil, when it is none."

	| run |
	run := aFEELScope run.
	^ run within: self do: [
			  [ self allow: (self type coerce: aValue in: run) in: aFEELScope ]
				  on: FEELFailure , ArithmeticError
				  do: [ :failure |
						  run addProblem: (FEELProblem text: failure messageText).
						  nil ] ]
]

{ #category : 'compiling' }
DMNColumn >> compileWith: aDMNCompiler names: aFEELNames [

	type := aDMNCompiler typeNamed: typeName in: self.
	tests := values ifNotNil: [ aDMNCompiler testsFor: values names: (aFEELNames with: '?' type: self staticType) in: self ]
]

{ #category : 'accessing' }
DMNColumn >> heading [
	"The text above my cells."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
DMNColumn >> staticType [

	^ self type
]

{ #category : 'accessing' }
DMNColumn >> tests [
	"The FEELUnaryTests of the values that I allow, or nil."

	^ tests
]

{ #category : 'printing' }
DMNColumn >> title [

	^ (name isNil and: [ label isNil ])
		  ifTrue: [ super title ]
		  ifFalse: [
				  'the {1} {2}' format: {
						  self kind.
						  (name ifNil: [ label ]) } ]
]

{ #category : 'accessing' }
DMNColumn >> type [

	^ type ifNil: [ FEELType any ]
]

{ #category : 'accessing' }
DMNColumn >> typeName [

	^ typeName
]

{ #category : 'accessing' }
DMNColumn >> typeName: aString [

	typeName := aString
]

{ #category : 'accessing' }
DMNColumn >> values [
	"The text of the values that the column allows, or nil."

	^ values
]

{ #category : 'accessing' }
DMNColumn >> values: aString [

	values := aString
]
