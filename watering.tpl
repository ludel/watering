<!DOCTYPE html>

<div class="row">
    <div class="one-half column">
        <form method="post" enctype="multipart/form-data" action="{{base_url}}">
            <label for="option">Temps d'activation (s)</label>
            <select id="option" name="duration">
                <option value="3">3</option>
                <option value="5">5</option>
                <option value="10">10</option>
                <option value="15">15</option>
                <option value="20">20</option>
                <option value="30">30</option>
                <option value="30">60</option>
                <option value="30">120</option>
            </select>
            <input class="button-primary" type="submit" value="Submit">
        </form>
    </div>

    <div class="one-half column">
        <div class="u-pull-right">
            <label>Activation manuelle</label>
            <a class="button button-primary" href="{{base_url}}/on">ON</a>
            <a class="button" href="{{base_url}}/off">OFF</a>
        </div>
    </div>
</div>

<hr>

<h5>Planification automatique</h5>
<form method="post" enctype="multipart/form-data" action="{{base_url}}/schedule">
    <div class="row">
        <div class="nine columns">
            <label for="time">Jour de la semaine</label>

            <input type="checkbox" name="monday"
                   % if 'monday' in days:
            checked
            % end
            />
            <span class="label-body">Lundi</span>

            <input type="checkbox" name="tuesday"
                   % if 'tuesday' in days:
            checked
            % end
            />
            <span class="label-body">Mardi</span>

            <input type="checkbox" name="wednesday"
                   % if 'wednesday' in days:
            checked
            % end
            />
            <span class="label-body">Mercredii</span>

            <input type="checkbox" name="thursday"
                   % if 'thursday' in days:
            checked
            % end
            />
            <span class="label-body">Jeudi</span>

            <input type="checkbox" name="friday"
                   % if 'friday' in days:
            checked
            % end
            />
            <span class="label-body">Vendredi</span>

            <input type="checkbox" name="saturday"
                   % if 'saturday' in days:
            checked
            % end
            />
            <span class="label-body">Samedi</span>

            <input type="checkbox" name="sunday"
                   % if 'sunday' in days:
            checked
            % end
            />
            <span class="label-body">Dimanche</span>
        </div>

        <div class="two columns">
            <label for="time">Heure</label>
            <input type="time" name="time" required id="time" value="{{time}}" style="width:80px"/>
        </div>

        <div class="one columns">
            <label for="duration">Durée</label>
            <input type="number" name="duration" required value="{{duration}}" id="duration" min="1" max="180"
                   style="width:60px"/>
        </div>
    </div>
    <input class="button-primary" type="submit" value="Submit">

</form>

<label>Configuration actuelle</label>
<p>{{', '.join(days)}} - {{time}} - {{duration}}{{'s' if duration else ''}}</p>

