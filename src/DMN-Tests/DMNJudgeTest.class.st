"
I compare 5,000 random expressions with Apache KIE, when the environment variable DMN_JUDGE names the script judge/run.sh of this repository. Prepare the script before, which needs Java 17 and Maven:

	judge/run.sh prepare
	DMN_JUDGE=$PWD/judge/run.sh pharo Pharo.image

Without the variable I only test the comparison itself.
"
Class {
	#name : 'DMNJudgeTest',
	#superclass : 'TestCase',
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'tests' }
DMNJudgeTest >> testAMissingValueIsAnError [

	| judge |
	judge := DMNJudge new.
	judge makeExpressions: 10 seed: 1.
	self
		should: [ judge readOthers: judge mine allButLast ]
		raise: Error
		whoseDescriptionIncludes: 'values for'
		description: 'It says how many'
]

{ #category : 'tests' }
DMNJudgeTest >> testAWrongValueIsFound [
	"One wrong value gives one difference, which no reason explains."

	| judge others index |
	judge := DMNJudge new.
	judge makeExpressions: 100 seed: 1.
	others := judge mine copy.
	index := others indexOf: 'true'.
	others at: index put: '"another"'.
	judge readOthers: others.
	self assert: judge unexplained size equals: 1.
	self assert: judge unexplained first mine equals: 'true'
]

{ #category : 'tests' }
DMNJudgeTest >> testEveryReasonNamesAPlaceInTheStandard [

	DMNJudgeReason all do: [ :each |
			self
				assert: ((each text beginsWith: 'Table ') or: [ (each text beginsWith: 'Grammar rule') or: [ each text beginsWith: '10.' ] ])
				description: each text ]
]

{ #category : 'tests' }
DMNJudgeTest >> testNoDifference [

	| judge |
	judge := DMNJudge new.
	judge makeExpressions: 100 seed: 1.
	judge readOthers: judge mine.
	self assertEmpty: judge differences
]

{ #category : 'tests' }
DMNJudgeTest >> testRandomExpressions [
	"Both engines give the same values, or the standard settles which one is right."

	| command judge |
	command := OSEnvironment current at: 'DMN_JUDGE' ifAbsent: [ ^ self skip ].
	self timeLimit: 10 minutes.
	judge := DMNJudge new.
	judge makeExpressions: 5000 seed: 20240110.
	judge runOther: command.
	self assertEmpty: judge unexplained
]
