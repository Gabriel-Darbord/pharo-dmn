"
I say that a text is no expression of FEEL, and where.

	[ FEEL expression: '1 + * 2' ] on: FEELSyntaxError do: [ :error | error position ] ""5""

Instance Variables
	source: the text of the whole expression
	position: the index of the first character that does not fit
"
Class {
	#name : 'FEELSyntaxError',
	#superclass : 'FEELException',
	#instVars : [
		'source',
		'position'
	],
	#category : 'DMN-FEEL-Exceptions',
	#package : 'DMN-FEEL',
	#tag : 'Exceptions'
}

{ #category : 'signaling' }
FEELSyntaxError class >> signal: aString source: anotherString at: anInteger [

	^ self new
		  setSource: anotherString position: anInteger;
		  signal: aString
]

{ #category : 'accessing' }
FEELSyntaxError >> messageText [
	"Show the text around the position too."

	source ifNil: [ ^ super messageText ].
	^ '{1}, at character {2} of {3}' format: {
			  super messageText.
			  position.
			  (source truncateTo: 100) }
]

{ #category : 'accessing' }
FEELSyntaxError >> position [

	^ position
]

{ #category : 'initialization' }
FEELSyntaxError >> setSource: aString position: anInteger [

	source := aString.
	position := anInteger
]

{ #category : 'accessing' }
FEELSyntaxError >> source [

	^ source
]
