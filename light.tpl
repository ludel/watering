<!DOCTYPE html>

<div class="row">
    <div class="one-half column">
        <form method="post" enctype="multipart/form-data" action="{{base_url}}">
            <label for="option">Temps d'activation</label>
            <select id="option" name="duration">
                <option value="3">3m</option>
                <option value="10">10m</option>
                <option value="30">30m</option>
                <option value="60">1h</option>
                <option value="180">3h</option>
                <option value="360">6h</option>
                <option value="540">9h</option>
                <option value="720">12h</option>
                <option value="1440">24h</option>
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
            <label for="start">Début</label>
            <input type="time" name="start" required id="start" value="{{start}}" style="width:70px"/>
        </div>

        <div class="one columns">
            <label for="end">Fin</label>
            <input type="time" name="end" required id="end" value="{{end}}" style="width:70px"/>
        </div>
    </div>
    <input class="button-primary" type="submit" value="Submit">

</form>

<label>Configuration actuelle</label>
<p>{{', '.join(days)}} - {{start}} - {{end}}</p>


<hr>

<h5>Niveau d'éclairage</h5>

<form method="post" enctype="multipart/form-data" action="{{base_url}}/level">
    <div>
        <input type="range" min="1" max="10" value="{{level}}" step="1" class="u-full-width" list="values" name="level">
        <datalist id="values">
            <option value="1" label="1"></option>
            <option value="2" label="2"></option>
            <option value="3" label="3"></option>
            <option value="4" label="4"></option>
            <option value="5" label="5"></option>
            <option value="6" label="6"></option>
            <option value="7" label="7"></option>
            <option value="8" label="8"></option>
            <option value="9" label="9"></option>
            <option value="10" label="10"></option>
        </datalist>
    </div>
    <input class="button-primary" type="submit" value="Submit">
</form>

<form method="post" enctype="multipart/form-data" action="{{base_url}}/set-min-max">
    <div class="row">
        <div class="six columns">
            <label for="minInput">Niveau Minimum</label>
            <select id="minInput" name="min" class="u-full-width">
                <option value="1"
                        %if min_level==1:
                        selected
                        %end
                >1
                </option>
                <option value="2"
                        %if min_level==2:
                        selected
                        %end
                >2
                </option>
                <option value="3"
                        %if min_level==3:
                        selected
                        %end
                >3
                </option>
                <option value="4"
                        %if min_level==4:
                        selected
                        %end
                >4
                </option>
                <option value="5"
                        %if min_level==5:
                        selected
                        %end
                >5
                </option>
                <option value="6"
                        %if min_level==6:
                        selected
                        %end
                >6
                </option>
                <option value="7"
                        %if min_level==7:
                        selected
                        %end
                >7
                </option>
                <option value="8"
                        %if min_level==8:
                        selected
                        %end
                >8
                </option>
                <option value="9"
                        %if min_level==9:
                        selected
                        %end
                >9
                </option>
                <option value="10"
                        %if min_level==10:
                        selected
                        %end
                >10
                </option>
            </select>
        </div>
        <div class="six columns">
            <label for="maxInput">Niveau Maximum</label>
            <select id="maxInput" name="max" class="u-full-width">
                <option value="1"
                        %if max_level==1:
                        selected
                        %end
                >1
                </option>
                <option value="2"
                        %if max_level==2:
                        selected
                        %end
                >2
                </option>
                <option value="3"
                        %if max_level==3:
                        selected
                        %end
                >3
                </option>
                <option value="4"
                        %if max_level==4:
                        selected
                        %end
                >4
                </option>
                <option value="5"
                        %if max_level==5:
                        selected
                        %end
                >5
                </option>
                <option value="6"
                        %if max_level==6:
                        selected
                        %end
                >6
                </option>
                <option value="7"
                        %if max_level==7:
                        selected
                        %end
                >7
                </option>
                <option value="8"
                        %if max_level==8:
                        selected
                        %end
                >8
                </option>
                <option value="9"
                        %if max_level==9:
                        selected
                        %end
                >9
                </option>
                <option value="10"
                        %if max_level==10:
                        selected
                        %end
                >10
                </option>
            </select>
        </div>
    </div>
    <input class="button-primary" type="submit" value="Submit">
</form>