"
I say that a model is wrong, and I name the element.

	[ DMNModel fromString: '<definitions/>' ] on: DMNError do: [ :error | error messageText ]

Instance Variables
	element: a DMNElement, or nil when the text is no model at all
"
Class {
	#name : 'DMNError',
	#superclass : 'FEELException',
	#instVars : [
		'element'
	],
	#category : 'DMN-Exceptions',
	#package : 'DMN',
	#tag : 'Exceptions'
}

{ #category : 'signalling' }
DMNError class >> signal: aString in: aDMNElement [

	^ self new
		  element: aDMNElement;
		  signal: aString
]

{ #category : 'accessing' }
DMNError >> element [

	^ element
]

{ #category : 'accessing' }
DMNError >> element: aDMNElement [

	element := aDMNElement
]

{ #category : 'accessing' }
DMNError >> messageText [
	"Name the element before the message."

	^ element
		  ifNil: [ super messageText ]
		  ifNotNil: [ String streamContents: [ :stream | stream << element path << ': ' << super messageText ] ]
]
