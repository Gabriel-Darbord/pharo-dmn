"
I test the patterns of matches, replace and split.
"
Class {
	#name : 'FEELRegexTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'tests' }
FEELRegexTest >> does: aString match: aPattern [

	^ FEEL evaluate: 'matches(s, p)' with: {
			  ('s' -> aString).
			  ('p' -> aPattern) }
]

{ #category : 'tests' }
FEELRegexTest >> testAWrongPatternHasAReason [

	self assertReasonOf: (FEEL expression: 'matches("a", "[a")') hasText: '[a'
]

{ #category : 'tests' }
FEELRegexTest >> testClasses [

	self assert: (self does: 'a1' match: '^\w\d$').
	self assert: (self does: 'x' match: '^[a-z-[aeiou]]$').
	self deny: (self does: 'e' match: '^[a-z-[aeiou]]$').
	self assert: (self does: 'A' match: '^\p{Lu}$')
]

{ #category : 'tests' }
FEELRegexTest >> testRepeats [

	self assert: (self does: 'aaa' match: '^a{2,3}$').
	self deny: (self does: 'aaaa' match: '^a{2,3}$').
	self assert: (self does: 'abab' match: '^(ab)\1$')
]

{ #category : 'tests' }
FEELRegexTest >> testReplaceWithGroups [

	self assert: (FEEL evaluate: 'replace("john smith", "(\w+)\s(\w+)", "$2 $1")') equals: 'smith john'
]

{ #category : 'tests' }
FEELRegexTest >> testSplit [

	self assert: (FEEL evaluate: 'split("a;b;;c", ";")') equals: #( 'a' 'b' '' 'c' )
]
