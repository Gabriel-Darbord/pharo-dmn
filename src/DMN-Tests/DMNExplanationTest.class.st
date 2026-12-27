"
I test what a run tells about its values: the rules, the cells, the problems, and the nodes that a decision needs.
"
Class {
	#name : 'DMNExplanationTest',
	#superclass : 'FEELTestCase',
	#instVars : [
		'run'
	],
	#category : 'DMN-Tests-Model',
	#package : 'DMN-Tests',
	#tag : 'Model'
}

{ #category : 'running' }
DMNExplanationTest >> setUp [
	"The price needs the ticket, and the ticket needs the age. Nothing needs the note."

	| model |
	super setUp.
	model := DMNModel named: 'Shop'.
	model addInput: 'Age' type: 'number'.
	(model addDecision: 'Ticket' type: 'string')
		requires: 'Age';
		expression: 'if Age < 18 then "reduced" else "full"'.
	(model addDecision: 'Note' type: 'string') expression: '"nobody asks"'.
	(model addDecision: 'Price' type: 'number')
		requires: 'Ticket';
		expression: (DMNDecisionTable new
				 input: 'Ticket';
				 output: 'Price' type: 'number';
				 rule: #( '"reduced"' ) gives: #( '5' );
				 rule: #( '"full"' ) gives: #( '10' );
				 yourself).
	run := model runWith: { ('Age' -> 12) }.
	run valueOf: 'Price'
]

{ #category : 'tests' }
DMNExplanationTest >> testExplanation [

	self assert: (run resultOf: 'Price') explanation withInternalLineEndings equals: 'Price is 5
	the table gives 5
		Ticket is "reduced"
		rule 1 matches, and is taken: "reduced" -> yes
		rule 2: "full" -> no
	Ticket is "reduced"
		Age is 12' withInternalLineEndings
]

{ #category : 'tests' }
DMNExplanationTest >> testProblem [

	run at: 'Age' put: nil.
	run valueOf: 'Price'.
	self assert: (run resultOf: 'Ticket') problems size equals: 1.
	self assert: (run resultOf: 'Ticket') explanation hasText: 'I cannot compare null with 18'.
	self assertEmpty: (run resultOf: 'Price') problems
]

{ #category : 'tests' }
DMNExplanationTest >> testValueThatNobodyNeeded [

	| result |
	result := run resultOf: 'Note'.
	self deny: result hasValue.
	self assert: result explanation equals: 'Note is not needed'.
	run valueOf: 'Note'.
	self assert: result value equals: 'nobody asks'
]
