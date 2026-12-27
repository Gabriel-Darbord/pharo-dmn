"
I read and run damaged expressions and models. Each one gives an answer or a FEELException with a text, in a limited time. Any other error is a fault of this library.

Instance Variables
	damager: a DMNDamager
"
Class {
	#name : 'DMNDamageTest',
	#superclass : 'TestCase',
	#instVars : [
		'damager'
	],
	#category : 'DMN-Tests-Damage',
	#package : 'DMN-Tests',
	#tag : 'Damage'
}

{ #category : 'running' }
DMNDamageTest >> assertNoProblem: aBlock in: aString [

	| problem |
	problem := self problemOf: aBlock.
	self assert: problem isNil description: [
			'{1} in: {2}' format: {
					problem.
					aString } ]
]

{ #category : 'accessing' }
DMNDamageTest >> defaultTimeLimit [
	"I do much work, and the computers of the checks are slow."

	^ 5 minutes
]

{ #category : 'running' }
DMNDamageTest >> longestTime [
	"The limits stop the work long before, on any computer."

	^ 20 seconds
]

{ #category : 'running' }
DMNDamageTest >> problemOf: aBlock [
	"Run the block, and answer what went wrong as a text, or nil when it gave an answer or a clear error."

	^ [
		  [
			  aBlock value.
			  nil ]
			  on: Error
			  do: [ :error | self problemOfError: error ] ] valueWithin: self longestTime onTimeout: [ 'It does not end' ]
]

{ #category : 'running' }
DMNDamageTest >> problemOfError: anError [

	^ ((anError isKindOf: FEELException) and: [ (anError messageText ifNil: [ '' ]) isNotEmpty ]) ifFalse: [
			  '{1}: {2}' format: {
					  anError class name.
					  anError description } ]
]

{ #category : 'running' }
DMNDamageTest >> runExpression: aString [

	| expression |
	expression := FEEL expression: aString.
	expression limits steps: 100000.
	expression value.
	expression problems do: [ :each | each text ]
]

{ #category : 'running' }
DMNDamageTest >> runModel: aString [
	"Do all that somebody can do with a model: read it, look for faults, run it, and ask why."

	| model |
	model := DMNModel fromString: aString.
	model problems do: [ :each | each text ].
	model faults do: [ :each | each text ].
	model decisions do: [ :each |
			| run |
			run := model newRun.
			run limits steps: 100000.
			model inputs withIndexDo: [ :input :index | run atNode: input put: (self someValues atWrap: index) ].
			(run resultOfNode: each) explanation ]
]

{ #category : 'running' }
DMNDamageTest >> setUp [

	super setUp.
	self timeLimit: 10 minutes.
	damager := DMNDamager seed: 20240110
]

{ #category : 'running' }
DMNDamageTest >> someValues [

	^ {
		  5.
		  'a'.
		  nil.
		  Date today.
		  true.
		  #( 1 2 ).
		  (Dictionary with: 'a' -> 1) }
]

{ #category : 'tests' }
DMNDamageTest >> testAnUnclearErrorIsFound [

	self assert: (self problemOf: [ Error signal: 'any error' ]) isNotNil.
	self assert: (self problemOf: [ FEELSyntaxError signal: '' ]) isNotNil.
	self assert: (self problemOf: [ FEEL evaluate: '1 +' ]) equals: nil.
	self assert: (self problemOf: [ FEEL evaluate: '1 + 1' ]) equals: nil
]

{ #category : 'tests' }
DMNDamageTest >> testDamagedExpressions [

	1000 timesRepeat: [
			| text |
			text := damager nextExpression.
			self assertNoProblem: [ self runExpression: text ] in: text ]
]

{ #category : 'tests' }
DMNDamageTest >> testDamagedModels [

	1000 timesRepeat: [
			| text |
			text := damager nextModel.
			self assertNoProblem: [ self runModel: text ] in: text ]
]
