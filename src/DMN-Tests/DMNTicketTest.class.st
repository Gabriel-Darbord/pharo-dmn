"
I am the example of the documentation: the tests of a decision table that somebody drew in an editor. The page docs/tests.md shows my methods, and DMNDocumentationTest compares them.
"
Class {
	#name : 'DMNTicketTest',
	#superclass : 'TestCase',
	#instVars : [
		'model'
	],
	#category : 'DMN-Tests-Documentation',
	#package : 'DMN-Tests',
	#tag : 'Documentation'
}

{ #category : 'helpers' }
DMNTicketTest >> priceAt: anAge member: aBoolean [

	^ model evaluate: 'Price' with: {
			  ('Age' -> anAge).
			  ('Member' -> aBoolean) }
]

{ #category : 'running' }
DMNTicketTest >> setUp [

	super setUp.
	model := DMNModel fromFile: DMNRepository directory / 'docs' / 'examples' / 'ticket.dmn'
]

{ #category : 'tests' }
DMNTicketTest >> testMembersPayLess [

	self assert: (self priceAt: 30 member: true) equals: 8
]

{ #category : 'tests' }
DMNTicketTest >> testPriceChangesAt18 [

	self assert: (self priceAt: 17 member: false) equals: 5.
	self assert: (self priceAt: 18 member: false) equals: 10
]

{ #category : 'tests' }
DMNTicketTest >> testTheTableHasNoFault [

	self assertEmpty: model problems.
	self assertEmpty: model faults
]

{ #category : 'tests' }
DMNTicketTest >> testTheThirdRuleGivesTheFullPrice [

	| run |
	run := model runWith: {
			       ('Age' -> 30).
			       ('Member' -> false) }.
	run valueOf: 'Price'.
	self assertCollection: (run tablesOf: 'Price') first matchedNumbers asArray equals: #( 3 )
]
