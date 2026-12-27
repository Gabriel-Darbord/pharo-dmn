"
I hold the assertions that the tests of FEEL and of the models share.
"
Class {
	#name : 'FEELTestCase',
	#superclass : 'TestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'testing' }
FEELTestCase class >> isAbstract [

	^ self == FEELTestCase
]

{ #category : 'asserting' }
FEELTestCase >> assert: aString gives: anObject [

	self assert: (FEEL evaluate: aString) equals: anObject asFEELValue
]

{ #category : 'asserting' }
FEELTestCase >> assert: aString hasText: aPart [
	"The part stands somewhere in the string."

	self assert: (aString includesSubstring: aPart) description: [ 'There is no "{1}" in: {2}' format: { aPart. aString } ]
]

{ #category : 'asserting' }
FEELTestCase >> assertReasonOf: aFEELExpression hasText: aPart [
	"The expression gives null, and its first problem says why."

	self assert: aFEELExpression value equals: nil.
	self assert: aFEELExpression problems first text hasText: aPart
]
