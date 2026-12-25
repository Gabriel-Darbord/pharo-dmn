"
I am the policy RULE ORDER: all rules that match give a list, in the order of the rules.
"
Class {
	#name : 'DMNRuleOrderPolicy',
	#superclass : 'DMNHitPolicy',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNRuleOrderPolicy class >> letter [

	^ 'R'
]

{ #category : 'accessing' }
DMNRuleOrderPolicy class >> policyName [

	^ 'RULE ORDER'
]

{ #category : 'testing' }
DMNRuleOrderPolicy >> isMultiple [

	^ true
]

{ #category : 'accessing' }
DMNRuleOrderPolicy >> typeOf: aFEELType [

	^ FEELType listOf: aFEELType
]

{ #category : 'evaluating' }
DMNRuleOrderPolicy >> valueOf: someMatches in: aFEELScope [

	^ someMatches collect: [ :each | self select: each ] as: Array
]
