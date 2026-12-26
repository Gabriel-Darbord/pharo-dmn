"
I am an expression that is written as a FEEL text.

	DMNLiteral text: 'Price * Quantity'

Instance Variables
	text: a String
	node: the FEELNode of the text
	language: the name of another expression language, or nil for FEEL
"
Class {
	#name : 'DMNLiteral',
	#superclass : 'DMNExpression',
	#instVars : [
		'text',
		'node',
		'language'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNLiteral class >> kind [

	^ 'literal expression'
]

{ #category : 'instance creation' }
DMNLiteral class >> text: aString [

	^ self new
		  text: aString;
		  yourself
]

{ #category : 'compiling' }
DMNLiteral >> compilePartsWith: aDMNCompiler names: aFEELNames [

	node := language
		        ifNil: [ aDMNCompiler expressionFor: text names: aFEELNames in: self ]
		        ifNotNil: [ aDMNCompiler break: text reason: 'I read FEEL only, and not ' , language in: self ]
]

{ #category : 'evaluating' }
DMNLiteral >> evaluateIn: aFEELScope [

	^ node valueIn: aFEELScope
]

{ #category : 'analysis' }
DMNLiteral >> isConstant [

	^ node isConstant
]

{ #category : 'accessing' }
DMNLiteral >> language [
	"Answer nil for FEEL."

	^ language
]

{ #category : 'accessing' }
DMNLiteral >> language: aString [

	language := aString
]

{ #category : 'accessing' }
DMNLiteral >> syntax [
	"The FEELNode of my text."

	^ node
]

{ #category : 'accessing' }
DMNLiteral >> text [

	^ text
]

{ #category : 'accessing' }
DMNLiteral >> text: aString [

	text := aString
]

{ #category : 'private' }
DMNLiteral >> typeOfParts [

	^ node staticType
]

{ #category : 'analysis' }
DMNLiteral >> valuePath [

	^ node valuePath
]

{ #category : 'printing' }
DMNLiteral >> writeTextOn: aStream [

	aStream
		nextPutAll: text;
		space
]
