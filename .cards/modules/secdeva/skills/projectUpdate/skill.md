# Update a security project to the current template

A security project (card type `secdeva/cardTypes/project2`) keeps the cards of the template version that it was created from. The content of most cards comes from reports, so it changes when the module is updated. This skill covers the rest. The list below shows what each project needs.

This skill is only for projects of the card type `secdeva/cardTypes/project2`. It is not for a project of the deprecated card type `secdeva/cardTypes/project` (Development project (deprecated)). Converting such a project to project2 is a different task. Do not use these steps for it.

Work on one project at a time. Before you change anything, tell the user what you will change, and ask them to confirm. Do not change text that the user wrote without asking.

## The projects that need an update

{{#each results}}
### {{{this.title}}} (`{{this.key}}`)

{{#if this.registersToMove}}
**Phase registers to move.** Move each register under its phase with `move_card`, and then set its title to "Activities" with `edit_card_metadata`:

{{#each this.registersToMove}}
- `{{this.key}}` "{{{this.title}}}" under the phase `{{this.phase.key}}` "{{{this.phase.title}}}"
{{/each}}

{{/if}}
{{#if this.titlesToUpdate}}
**Titles to update.** The template renamed these activities. Set the new title with `edit_card_metadata`:

{{#each this.titlesToUpdate}}
- `{{this.key}}` "{{{this.title}}}" to "{{{this.newTitle}}}"
{{/each}}

{{/if}}
{{#if this.fieldsToSet}}
**Settings to set.** These fields have no value. Set the value of the template with `edit_card_metadata`:

{{#each this.fieldsToSet}}
- `{{this.card}}`: `{{this.field}}` to `{{this.value}}`
{{/each}}

{{/if}}
{{#if this.registerOrder}}
**The order of the registers.** The registers under "Registers" are not in the order in which the phases use them. The button puts them in this order, as described in "The button" below:

{{#each this.registerOrder}}
- `{{this.key}}` "{{{this.title}}}"
{{/each}}

{{/if}}
{{#if this.projectCardOutdated}}
**The project card.** The card has the content of an earlier template. The button updates it, as described in "The button" below.

{{/if}}
{{#if this.earlierDescription}}
**The earlier text of the project card.** Help the user to tidy it, as described in "Tidy the earlier project description" below:

{{#each this.earlierDescription}}
- `{{this.key}}` "{{{this.title}}}"
{{/each}}

{{/if}}
{{#if this.removedTemplateCards}}
**Pages that the template no longer has.** Ask the user whether to remove them, as described in "Remove the old pages" below:

{{#each this.removedTemplateCards}}
- `{{this.key}}` "{{{this.title}}}"
{{/each}}

{{/if}}
{{#if this.oldCardTypes}}
**Registers with an old card type.** These registers have the card type `secdeva/cardTypes/register` of the template before v1.6.1. No tool can change the card type of a card. Tell the user that the rules of the module do not find these registers by their card type, so, for example, the phase registers stay under the activity register. Do not try to fix this.

{{#each this.oldCardTypes}}
- `{{this.key}}` "{{{this.title}}}" has the card type `{{this.cardType}}`. The current template uses `{{this.templateCardType}}`.
{{/each}}

{{/if}}
{{/each}}
## The button

The phase pages show the block "Update the project" with the button "Update the project". The project card of an earlier template cannot show it, because its content is the earlier text. After the update, the project card shows the block for the changes that are left. One click makes all the changes that need no decision:

- It moves the phase registers under their phases and renames them "Activities".
- It updates the titles that are still the old titles of the template.
- It sets the empty severities of the Security issues list.
- It puts the registers under "Registers" in the order in which the phases use them (`secdeva_registerOrder` in `secdeva/calculations/registerPlaces`). A project in another order can need a second click.
- It creates the page "Earlier project description" under the project card and copies the content of the project card to it. Then it copies the content of the project card of the template to the project card, and sets the field `secdeva/fieldTypes/guidedSetUp` to `false`. The card then shows the dashboard. In the state Draft, it also shows the open steps of the set-up.

Ask the user to click the button on a phase page, and then get this skill again to see what is left. You cannot click the button.

If the user wants you to make these changes instead, use `move_card` and `edit_card_metadata` for the registers, the titles, and the severities as listed above. For the order of the registers, use `rank_card_after` to rank each register after the one before it in the list above. For the project card, create the page with `create_card(template="base/templates/page", parentKey="<project>")`, set its title to "Earlier project description", and copy the content of the project card to it with `edit_card_content`. Then set the content of the project card to exactly:

```
\{{#report}}
  "name": "secdeva/reports/projectSetUp"
\{{/report}}

\{{#report}}
  "name": "secdeva/reports/projectDashboard"
\{{/report}}
```

Set `secdeva/fieldTypes/guidedSetUp` to `false` last. The field is a boolean: give the value `false`, not a string. The project no longer needs this step when the field has a value.

## Tidy the earlier project description

The page "Earlier project description" has the text that was on the project card in the earlier template: the scope, the security objectives, the stakeholders, the success metrics, the milestones, the adoption step, and the activation.

1. Read the page with `get_card`.
2. Find the text that the user wrote. The earlier template marked the text for the user with `#TODO: ...#`. A section that still has only its `#TODO` text, and the fixed instructions of the template (for example "Set the owner of this card to the person who is responsible ...", the adoption step text, the milestone tips, and "Once you have filled in this template ..."), are not the text of the user.
3. The `field` macros of the owner, the adoption step, and the adoption step justification showed fields of the project card. The project card shows these fields now. On the page, the adoption step macros show a macro error, and the owner macro shows the owner of the page. Remove these macros.
4. The section "The scope of this secure development project" asked for what the product is, who it serves, and its value. The project card has the field `secdeva/fieldTypes/description` for this, in one or two sentences. If the user wrote this text, propose to set the field to it, shortened if needed, with `edit_card_metadata`.
5. The intended purpose and the scope of the product also fit the security context document of the activity "Document product security context". Mention it, but do not move text there without asking.
6. Show the user the text that is left, and propose to keep it on the page, with only the text of the user, and a new title, for example "Project description", with `edit_card_metadata`. If nothing is left, propose to remove the page with `remove_card`. Make each change only after the user confirms.

The project needs an update while it has a page with the title "Earlier project description" under the project card. The notice on the phase pages and the project card shows until the user removes the page or gives it another title.

## Remove the old pages

The current template has no page "Getting started", and the project card shows what the page "Status & next steps" showed. Both pages show reports and contain no text of the user. Old links to "Status & next steps" open the project card when the page is gone.

1. Check with `list_cards` or `get_card` that the page has no child cards. If it has, ask the user where to move them, and move them with `move_card` first.
2. Ask the user whether to remove the page. Remove it with `remove_card` only when they confirm. The removal cannot be undone.

## Check the result

Get this skill again. A project is not listed when nothing that a tool can change is left. Registers with an old card type alone do not list a project, because no tool can change them.
