"
I test a model that is written in Pharo.
"
Class {
	#name : 'DMNModelTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-Model',
	#package : 'DMN-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
DMNModelTest >> shop [
	"A model written in Pharo: the ticket needs the age, and the price needs the ticket."

	| model table |
	model := DMNModel named: 'Shop'.
	model addInput: 'Age of the guest' type: 'number'.
	(model addDecision: 'Ticket' type: 'string')
		requires: 'Age of the guest';
		expression: 'if Age of the guest < 18 then "reduced" else "full"'.
	table := DMNDecisionTable new.
	table
		input: 'Ticket';
		output: 'Price' type: 'number';
		rule: #( '"reduced"' ) gives: #( '5' );
		rule: #( '"full"' ) gives: #( '10' ).
	(model addDecision: 'Price' type: 'number')
		requires: 'Ticket';
		expression: table.
	^ model
]

{ #category : 'tests' }
DMNModelTest >> testChangeAfterARun [

	| model |
	model := self shop.
	self assert: (model evaluate: 'Ticket' with: { ('Age of the guest' -> 12) }) equals: 'reduced'.
	(model decisionNamed: 'Ticket') expression: '"none"'.
	self assert: (model evaluate: 'Ticket' with: { ('Age of the guest' -> 12) }) equals: 'none'
]

{ #category : 'tests' }
DMNModelTest >> testCircle [

	| model |
	model := DMNModel named: 'm'.
	model addDecision: 'a' type: nil.
	(model addDecision: 'b' type: nil)
		requires: 'a';
		expression: 'a'.
	(model decisionNamed: 'a')
		requires: 'b';
		expression: 'b'.
	self
		should: [ model evaluate: 'a' with: {  } ]
		raise: DMNError
		whoseDescriptionIncludes: 'needs its own value'
		description: 'A circle is refused'
]

{ #category : 'tests' }
DMNModelTest >> testModelWrittenInPharo [

	self assert: (self shop evaluate: 'Price' with: { ('Age of the guest' -> 12) }) equals: 5.
	self assert: (self shop evaluate: 'Price' with: { ('Age of the guest' -> 40) }) equals: 10
]

{ #category : 'tests' }
DMNModelTest >> testNameThatIsMissing [

	self
		should: [ self shop evaluate: 'Prices' with: {  } ]
		raise: DMNError
		whoseDescriptionIncludes: 'Prices'
		description: 'The error names what is missing'.
	self should: [ (self shop addDecision: 'Sum' type: nil) requires: 'Nobody' ] raise: DMNError
]

{ #category : 'tests' }
DMNModelTest >> testNameThatIsTaken [

	self should: [ self shop addInput: 'Price' type: 'number' ] raise: DMNError
]

{ #category : 'tests' }
DMNModelTest >> testNeededNameOnly [
	"A decision sees what it requires, and nothing else."

	| model run |
	model := DMNModel named: 'm'.
	model addInput: 'a' type: 'number'.
	(model addDecision: 'b' type: nil) expression: 'a'.
	run := model runWith: { ('a' -> 1) }.
	self assert: (run valueOf: 'b') equals: nil.
	self assert: run problems first text hasText: 'a'
]
