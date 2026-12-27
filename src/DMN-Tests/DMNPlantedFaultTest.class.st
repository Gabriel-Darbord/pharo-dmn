"
I test the tests: I plant a fault in a method of the library, and the cases of the official kit must find it. The method is itself again at the end.

I plant faults for the comparison with the other engine too: no DMNJudgeReason may explain what a fault changes.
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
DMNPlantedFaultTest >> do: aBlock while: aMethod is: aString [
	"Run the block while the method has another source. Only the dictionary of the class changes, so no tool sees the change."

	| class |
	class := aMethod methodClass.
	[
		class addSelectorSilently: aMethod selector withMethod: (class compiler compile: aString).
		aBlock value ] ensure: [ class addSelectorSilently: aMethod selector withMethod: aMethod ]
]

{ #category : 'running' }
DMNPlantedFaultTest >> do: aBlock with: aText insteadOf: anotherText in: aMethod [
	"Run the block while the method has the wrong text."

	self assert: (aMethod sourceCode includesSubstring: anotherText).
	self do: aBlock while: aMethod is: (aMethod sourceCode copyReplaceAll: anotherText with: aText)
]

{ #category : 'running' }
DMNPlantedFaultTest >> failedCases [

	^ DMNKit new cases reject: [ :each | each problem isNil or: [ each exception isNotNil ] ]
]

{ #category : 'running' }
DMNPlantedFaultTest >> judge [
	"The other engine is Apache KIE when the environment variable DMN_JUDGE names its script. Without it, this library without a fault stands for the other engine."

	| judge |
	judge := DMNJudge new.
	judge makeExpressions: 1000 seed: 20240110.
	OSEnvironment current
		at: 'DMN_JUDGE'
		ifPresent: [ :command | judge runOther: command ]
		ifAbsent: [ judge readOthers: judge mine ].
	^ judge
]

{ #category : 'tests' }
DMNPlantedFaultTest >> testADurationCutToWholeSeconds [

	| judge |
	judge := self judge.
	self
		do: [
				judge evaluate.
				self denyEmpty: judge unexplained ]
		with: 'aValue amount // 1000000000'
		insteadOf: 'aValue amount'
		in: FEELDurationType >> #rankOf:beside:
]

{ #category : 'tests' }
DMNPlantedFaultTest >> testAFunctionThatGivesAnEmptyList [

	| judge |
	judge := self judge.
	{
		(FEELLibrary >> #entriesOf:).
		(FEELLibrary >> #sort:by:).
		(FEELLibrary >> #distinct:) } do: [ :method |
			self
				do: [
						judge evaluate.
						self denyEmpty: judge unexplained ]
				while: method
				is: method sourceCode lines first , ' ^ #(  )' ]
]

{ #category : 'tests' }
DMNPlantedFaultTest >> testAFunctionThatGivesNull [
	"The random expressions show it, and no reason explains it. The few functions that they never call are for the official cases."

	| judge right missed |
	judge := self judge.
	right := judge mine.
	self assertEmpty: judge unexplained.
	missed := OrderedCollection new.
	(FEELLibrary methods select: [ :each | each pragmas anySatisfy: [ :pragma | pragma selector beginsWith: 'feel:' ] ]) , {
		(FEELQuantifiedNode >> #evaluateIn:).
		(FEELMembershipNode >> #evaluateIn:).
		(FEELFilterNode >> #evaluateIn:) } do: [ :method |
			self
				do: [
						judge evaluate.
						judge mine = right
							ifTrue: [ missed add: method selector ]
							ifFalse: [ self assert: judge unexplained isNotEmpty description: method selector ] ]
				while: method
				is: method sourceCode lines first , ' FEELFailure signal: ''A planted fault''' ].
	self assert: missed size < 20 description: [ missed asArray printString ]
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
