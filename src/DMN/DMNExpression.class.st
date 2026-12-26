"
I am an expression of a model: a FEEL text or one of the boxes that the standard draws. My subclasses say how to get the value.

Instance Variables
	typeName: the name of the type of my value, or nil
	type: a FEELType
"
Class {
	#name : 'DMNExpression',
	#superclass : 'DMNElement',
	#instVars : [
		'typeName',
		'type'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'converting' }
DMNExpression >> asDMNExpression [

	^ self
]

{ #category : 'compiling' }
DMNExpression >> compilePartsWith: aDMNCompiler names: aFEELNames [

	self children do: [ :each | each compileWith: aDMNCompiler names: aFEELNames ]
]

{ #category : 'compiling' }
DMNExpression >> compileWith: aDMNCompiler names: aFEELNames [

	type := aDMNCompiler typeNamed: typeName in: self.
	self compilePartsWith: aDMNCompiler names: aFEELNames
]

{ #category : 'private' }
DMNExpression >> convert: aValue in: aFEELRun [

	^ self type coerce: aValue in: aFEELRun
]

{ #category : 'evaluating' }
DMNExpression >> evaluateIn: aFEELScope [

	self subclassResponsibility
]

{ #category : 'analysis' }
DMNExpression >> isConstant [
	"Say whether my value is known to be the same in every run."

	^ false
]

{ #category : 'accessing' }
DMNExpression >> staticType [
	"What is known about the type of my value before a run."

	^ self type isAny
		  ifTrue: [ self typeOfParts ]
		  ifFalse: [ type ]
]

{ #category : 'accessing' }
DMNExpression >> text [
	"The texts of all my parts. An expression of FEEL around me looks for a name in them."

	^ String streamContents: [ :stream | self allElementsDo: [ :each | each writeTextOn: stream ] ]
]

{ #category : 'accessing' }
DMNExpression >> type [
	"The type that the model gives to my value."

	^ type ifNil: [ FEELType any ]
]

{ #category : 'accessing' }
DMNExpression >> typeName [

	^ typeName
]

{ #category : 'accessing' }
DMNExpression >> typeName: aString [

	typeName := aString
]

{ #category : 'private' }
DMNExpression >> typeOfParts [

	^ FEELType any
]

{ #category : 'evaluating' }
DMNExpression >> valueIn: aFEELScope [
	"Answer my value, or nil when an operation fails. The run keeps the reason."

	| run |
	run := aFEELScope run.
	run step.
	^ run within: self do: [
			  [ self convert: (self evaluateIn: aFEELScope) in: run ]
				  on: FEELFailure , ArithmeticError
				  do: [ :failure |
						  run addProblem: (FEELProblem text: failure messageText).
						  nil ] ]
]

{ #category : 'analysis' }
DMNExpression >> valuePath [
	"The names that lead to my value, or nil when it is computed."

	^ nil
]
