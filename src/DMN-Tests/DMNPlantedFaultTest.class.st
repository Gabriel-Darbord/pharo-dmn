"
I test the tests: I plant a fault in a method of the library, and the cases of the official kit must find it. The method is itself again at the end.
"
Class {
	#name : 'DMNPlantedFaultTest',
	#superclass : 'TestCase',
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'asserting' }
DMNPlantedFaultTest >> assertFoundWith: aText insteadOf: anotherText in: aMethod [

	self
		do: [ self denyEmpty: self failedCases ]
		with: aText
		insteadOf: anotherText
		in: aMethod.
	self assert: aMethod methodClass >> aMethod selector identicalTo: aMethod
]

{ #category : 'accessing' }
DMNPlantedFaultTest >> defaultTimeLimit [
	"I do much work, and the computers of the checks are slow."

	^ 5 minutes
]

{ #category : 'running' }
DMNPlantedFaultTest >> do: aBlock with: aText insteadOf: anotherText in: aMethod [
	"Run the block while the method has the wrong text. Only the dictionary of the class changes, so no tool sees the change."

	| class wrong |
	class := aMethod methodClass.
	self assert: (aMethod sourceCode includesSubstring: anotherText).
	wrong := class compiler compile: (aMethod sourceCode copyReplaceAll: anotherText with: aText).
	[
		class addSelectorSilently: aMethod selector withMethod: wrong.
		aBlock value ] ensure: [ class addSelectorSilently: aMethod selector withMethod: aMethod ]
]

{ #category : 'running' }
DMNPlantedFaultTest >> failedCases [

	^ DMNKit new cases reject: [ :each | each problem isNil or: [ each exception isNotNil ] ]
]

{ #category : 'tests' }
DMNPlantedFaultTest >> testANameWithASpaceCutInTwo [

	self assertFoundWith: '^ name copyUpTo: Character space' insteadOf: '^ name' in: FEELNames >> #longestIn:at:
]

{ #category : 'tests' }
DMNPlantedFaultTest >> testAPolicyThatTakesTheWrongRule [

	self assertFoundWith: 'someMatches last' insteadOf: 'someMatches first' in: DMNFirstPolicy >> #valueOf:in:.
	self
		assertFoundWith: '(self ranked: someMatches) last'
		insteadOf: '(self ranked: someMatches) first'
		in: DMNPriorityPolicy >> #valueOf:in:
]

{ #category : 'tests' }
DMNPlantedFaultTest >> testAnOpenEndReadAsClosed [

	self assertFoundWith: 'included: true' insteadOf: 'included: lastIncluded' in: FEELParser >> #parseRangeFrom:first:included:
]
