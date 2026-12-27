"
I am one line of a DMNContext, or one argument of a DMNInvocation: a name and an expression.

Instance Variables
	typeName: the name of my type, or nil
	type: a FEELType
	expression: a DMNExpression, or nil
"
Class {
	#name : 'DMNContextEntry',
	#superclass : 'DMNElement',
	#instVars : [
		'typeName',
		'type',
		'expression'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNContextEntry class >> kind [

	^ 'entry'
]

{ #category : 'instance creation' }
DMNContextEntry class >> name: aString typeName: anotherString [

	^ self new
		  name: aString;
		  typeName: anotherString;
		  yourself
]

{ #category : 'enumerating' }
DMNContextEntry >> children [

	^ expression ifNil: [ #(  ) ] ifNotNil: [ { expression } ]
]

{ #category : 'compiling' }
DMNContextEntry >> compileWith: aDMNCompiler names: aFEELNames [

	type := aDMNCompiler typeNamed: typeName in: self.
	expression ifNotNil: [ expression compileWith: aDMNCompiler names: aFEELNames ]
]

{ #category : 'evaluating' }
DMNContextEntry >> convert: aValue in: aFEELRun [
	"Answer the value as one of my type, or nil when it is none."

	^ [ self type coerce: aValue in: aFEELRun ]
		  on: FEELFailure , ArithmeticError
		  do: [ :failure |
				  aFEELRun within: self do: [ aFEELRun addProblem: (FEELProblem text: failure messageText) ].
				  nil ]
]

{ #category : 'accessing' }
DMNContextEntry >> expression [

	^ expression
]

{ #category : 'accessing' }
DMNContextEntry >> expression: aDMNExpression [

	expression := self own: aDMNExpression
]

{ #category : 'accessing' }
DMNContextEntry >> staticType [

	^ (self type isAny and: [ expression isNotNil ])
		  ifTrue: [ expression staticType ]
		  ifFalse: [ self type ]
]

{ #category : 'accessing' }
DMNContextEntry >> type [

	^ type ifNil: [ FEELType any ]
]

{ #category : 'accessing' }
DMNContextEntry >> typeName [

	^ typeName
]

{ #category : 'accessing' }
DMNContextEntry >> typeName: aString [

	typeName := aString
]

{ #category : 'evaluating' }
DMNContextEntry >> valueIn: aFEELScope [

	| run |
	run := aFEELScope run.
	expression ifNil: [
			run within: self do: [ run addProblem: (FEELProblem text: 'There is no expression') ].
			^ nil ].
	^ self convert: (expression valueIn: aFEELScope) in: run
]
