"
I test names with spaces and with signs. The parser finds them because it knows the names in reach.
"
Class {
	#name : 'FEELNamesTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'tests' }
FEELNamesTest >> testAWordIsNotCut [

	| expression |
	expression := FEEL expression: 'Order Totals'.
	expression at: 'Order Total' put: 1.
	self assertReasonOf: expression hasText: 'Order Totals'
]

{ #category : 'tests' }
FEELNamesTest >> testAnUnknownNameHasAReason [

	self assertReasonOf: (FEEL expression: 'Unknown + 1') hasText: 'Unknown'
]

{ #category : 'tests' }
FEELNamesTest >> testMembersWithSpaces [

	self assert: (FEEL evaluate: '{first name: "Ada", full name: first name + " L"}.full name') equals: 'Ada L'.
	self
		assert: (FEEL
				 evaluate: 'Applicant.Date of Birth.year'
				 with: { ('Applicant' -> (Dictionary with: 'Date of Birth' -> (Date year: 1990 month: 2 day: 3))) })
		equals: 1990
]

{ #category : 'tests' }
FEELNamesTest >> testNameWithAKeyword [

	self
		assert: (FEEL evaluate: 'if Date of birth and place = 1 then "yes" else "no"' with: { ('Date of birth and place' -> 1) })
		equals: 'yes'
]

{ #category : 'tests' }
FEELNamesTest >> testNameWithSigns [
	"A name in reach may hold the sign of an operator."

	self
		assert: (FEEL evaluate: 'a-b' with: {
					 ('a-b' -> 1).
					 ('a' -> 5).
					 ('b' -> 3) })
		equals: 1.
	self
		assert: (FEEL evaluate: 'a - b' with: {
					 ('a-b' -> 1).
					 ('a' -> 5).
					 ('b' -> 3) })
		equals: 2
]

{ #category : 'tests' }
FEELNamesTest >> testNameWithSpaces [

	self assert: (FEEL evaluate: 'Monthly Salary * 12' with: { ('Monthly Salary' -> 10) }) equals: 120.
	self
		assert: (FEEL
				 evaluate: 'Monthly
		Salary * 12'
				 with: { ('Monthly Salary' -> 10) })
		equals: 120
]

{ #category : 'tests' }
FEELNamesTest >> testTheLongestNameWins [

	self
		assert: (FEEL evaluate: 'Order Total - Order' with: {
					 ('Order' -> 3).
					 ('Order Total' -> 10) })
		equals: 7
]
