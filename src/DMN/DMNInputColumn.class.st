"
I am a column of conditions. The cells test the value of my expression.

Instance Variables
	expression: a DMNLiteral
"
Class {
	#name : 'DMNInputColumn',
	#superclass : 'DMNColumn',
	#instVars : [
		'expression'
	],
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNInputColumn class >> kind [

	^ 'input'
]

{ #category : 'enumerating' }
DMNInputColumn >> children [

	^ { expression }
]

{ #category : 'compiling' }
DMNInputColumn >> compileWith: aDMNCompiler names: aFEELNames [

	expression compileWith: aDMNCompiler names: aFEELNames.
	super compileWith: aDMNCompiler names: aFEELNames
]

{ #category : 'accessing' }
DMNInputColumn >> expression [

	^ expression
]

{ #category : 'accessing' }
DMNInputColumn >> expression: aDMNLiteral [

	expression := self own: aDMNLiteral
]

{ #category : 'accessing' }
DMNInputColumn >> heading [
	"The text above my cells."

	^ (label isNil or: [ label isEmpty ])
		  ifTrue: [ expression text trimBoth ]
		  ifFalse: [ label ]
]

{ #category : 'accessing' }
DMNInputColumn >> plainName [
	"Answer the name that my expression begins with when it is a name or a path such as Person.Age, or nil."

	| text |
	text := expression text trimBoth.
	^ (text isNotEmpty and: [
			   (FEELNames isStart: text first) and: [
				   text allSatisfy: [ :each | (FEELNames isPart: each) or: [ each = Character space or: [ each = $. ] ] ] ] ]) ifTrue: [
		  (text copyUpTo: $.) trimBoth ]
]

{ #category : 'accessing' }
DMNInputColumn >> staticType [

	^ self type isAny
		  ifTrue: [ expression staticType ]
		  ifFalse: [ type ]
]

{ #category : 'printing' }
DMNInputColumn >> title [

	^ 'the input {1}' format: { (label ifNil: [ expression text trimBoth ]) }
]

{ #category : 'evaluating' }
DMNInputColumn >> valueIn: aFEELScope [

	^ self check: (expression valueIn: aFEELScope) in: aFEELScope
]
